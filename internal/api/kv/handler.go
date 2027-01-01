// Package kv —— opic-kv 业务域通用查询控制器（v1：只读）。
// 从本体注册表(M1)动态发现聚合根 → 通用列表/详情/Schema。
package kv

import (
	"fmt"
	"regexp"
	"strings"

	"github.com/gin-gonic/gin"

	"gitcode.com/opic-ontology/opic-techbase/internal/api/common"
	"gitcode.com/opic-ontology/opic-techbase/internal/pkg/ontology"
	"gitcode.com/opic-ontology/opic-techbase/internal/store"
)

var reg *ontology.Registry

func SetRegistry(r *ontology.Registry) { reg = r }

// tableName 聚合根 alias → 表名（kv_<alias 全小写>）
func tableName(alias string) string {
	return "kv_" + strings.ToLower(alias)
}

// List GET /api/kv/:alias 列表（分页）
func List(c *gin.Context) {
	alias := c.Param("alias")
	agg, ok := resolveAlias(alias)
	if !ok {
		common.FailJSON(c, fmt.Errorf("未知聚合根: %s", alias))
		return
	}
	alias = aliasOf(agg)
	page, size := common.PageOf(c)
	rows, total, err := store.QueryPageKV(tableName(alias), page, size)
	if err != nil {
		common.FailJSON(c, err)
		return
	}
	common.OKJSON(c, gin.H{"list": rows, "total": total, "page": page, "size": size}, "")
}

// Get GET /api/kv/:alias/:id 详情
func Get(c *gin.Context) {
	alias := c.Param("alias")
	id := c.Param("id")
	agg, ok := resolveAlias(alias)
	if !ok {
		common.FailJSON(c, fmt.Errorf("未知聚合根: %s", alias))
		return
	}
	row, err := store.QueryByIDKV(tableName(aliasOf(agg)), id)
	if err != nil {
		common.FailJSON(c, err)
		return
	}
	common.OKJSON(c, row, "")
}

// Schema GET /api/kv/schema 返回 M1 聚合根清单 + 字典
func Schema(c *gin.Context) {
	aggs := []map[string]any{}
	for _, v := range reg.Aggregates {
		aggs = append(aggs, v)
	}
	dicts := []map[string]any{}
	for _, v := range reg.DataDictionaries {
		dicts = append(dicts, v)
	}
	common.OKJSON(c, gin.H{"aggregates": aggs, "dictionaries": dicts}, "")
}

// Create POST /api/kv/:alias 新增（PK 自动生成，refRules 校验）
func Create(c *gin.Context) {
	alias := c.Param("alias")
	agg, ok := resolveAlias(alias)
	if !ok {
		common.FailJSON(c, fmt.Errorf("未知聚合根: %s", alias))
		return
	}
	body := common.BindJSON(c)
	table := tableName(aliasOf(agg))

	// refRules 校验
	if errs := validateAttrRules(agg, body); len(errs) > 0 {
		common.FailJSON(c, fmt.Errorf("校验失败: %s", strings.Join(errs, "; ")))
		return
	}

	// 自动生成 PK（前缀 = 前3字母大写 + 4位流水）
	pkAttr := pkOf(agg)
	pkVal := nextPK(table, pkAttr["name"].(string))
	body[pkAttr["name"].(string)] = pkVal

	// 移除 createdX/updatedX（引擎管）
	for _, sf := range []string{"createdBy","createdAt","updatedBy","updatedAt","flag"} {
		delete(body, sf)
	}

	cols := make([]string, 0, len(body))
	vals := make([]any, 0, len(body))
	for k, v := range body {
		cols = append(cols, k)
		vals = append(vals, v)
	}
	placeholders := make([]string, len(cols))
	for i := range placeholders { placeholders[i] = fmt.Sprintf("$%d", i+1) }
	sql := fmt.Sprintf("INSERT INTO %s (%s) VALUES (%s)",
		table, strings.Join(cols, ","), strings.Join(placeholders, ","))
	if err := store.DB.Exec(sql, vals...).Error; err != nil {
		common.FailJSON(c, err)
		return
	}
	common.OKJSON(c, gin.H{"ok": true, "id": pkVal}, "录入成功")
}

// Update PUT /api/kv/:alias/:id 按 PK 更新
func Update(c *gin.Context) {
	alias := c.Param("alias")
	id := c.Param("id")
	agg, ok := resolveAlias(alias)
	if !ok {
		common.FailJSON(c, fmt.Errorf("未知聚合根: %s", alias))
		return
	}
	body := common.BindJSON(c)
	pkAttr := pkOf(agg)
	pkName := pkAttr["name"].(string)

	if errs := validateAttrRules(agg, body); len(errs) > 0 {
		common.FailJSON(c, fmt.Errorf("校验失败: %s", strings.Join(errs, "; ")))
		return
	}
	delete(body, pkName)
	for _, sf := range []string{"createdBy","createdAt","updatedBy","updatedAt","flag"} {
		delete(body, sf)
	}
	if len(body) == 0 {
		common.FailJSON(c, fmt.Errorf("无可更新字段"))
		return
	}
	sets := make([]string, 0, len(body))
	vals := make([]any, 0, len(body)+1)
	i := 1
	for k, v := range body {
		sets = append(sets, fmt.Sprintf("%s=$%d", k, i))
		vals = append(vals, v)
		i++
	}
	vals = append(vals, id)
	sql := fmt.Sprintf("UPDATE %s SET %s WHERE %s=$%d",
		tableName(aliasOf(agg)), strings.Join(sets, ","), pkName, i)
	if err := store.DB.Exec(sql, vals...).Error; err != nil {
		common.FailJSON(c, err)
		return
	}
	common.OKJSON(c, gin.H{"ok": true, "id": id}, "更新成功")
}

// Delete DELETE /api/kv/:alias/:id 物理删除（v1，后续可加逻辑作废）
func Delete(c *gin.Context) {
	alias := c.Param("alias")
	id := c.Param("id")
	agg, ok := resolveAlias(alias)
	if !ok {
		common.FailJSON(c, fmt.Errorf("未知聚合根: %s", alias))
		return
	}
	pkAttr := pkOf(agg)
	sql := fmt.Sprintf("DELETE FROM %s WHERE %s=$1", tableName(aliasOf(agg)), pkAttr["name"].(string))
	if err := store.DB.Exec(sql, id).Error; err != nil {
		common.FailJSON(c, err)
		return
	}
	common.OKJSON(c, gin.H{"ok": true}, "删除成功")
}

// ---- helpers ----

func resolveAlias(alias string) (map[string]any, bool) {
	// Aggregates 以 id(AGG-XXX-001) 为 key，alias 是字段；按 alias 匹配
	for _, v := range reg.Aggregates {
		a, _ := v["alias"].(string)
		n, _ := v["name"].(string)
		if strings.EqualFold(a, alias) || strings.EqualFold(n, alias) {
			return v, true
		}
	}
	return nil, false
}

func pkOf(agg map[string]any) map[string]any {
	attrs, _ := agg["attributes"].([]any)
	for _, a := range attrs {
		am, _ := a.(map[string]any)
		if am == nil { continue }
		if am["unique"] == true && am["required"] == true {
			return am
		}
	}
	// fallback: 第一个属性
	if len(attrs) > 0 {
		if am, ok := attrs[0].(map[string]any); ok { return am }
	}
	return map[string]any{"name": "id"}
}

// nextPK 生成前缀+4位流水号（查当前最大）
func nextPK(table, pkCol string) string {
	prefix := pkPrefix(pkCol)
	var maxID *string
	store.DB.Raw(fmt.Sprintf("SELECT MAX(%s) FROM %s", pkCol, table)).Scan(&maxID)
	if maxID == nil {
		return fmt.Sprintf("%s%04d", pkPrefix(pkCol), 1)
	}
	// 从 maxID 提取数字
	num := 0
	if len(*maxID) > len(prefix) {
		fmt.Sscanf((*maxID)[len(prefix):], "%d", &num)
	}
	return fmt.Sprintf("%s%04d", prefix, num+1)
}

func pkPrefix(pkCol string) string {
	// tenantNo → TEN, nsNo → KNS, cacheKey → KEY
	s := pkCol
	// 取前3个字母大写
	if len(s) >= 3 {
		return strings.ToUpper(s[:3])
	}
	return strings.ToUpper(s)
}

// validateAttrRules 执行 M1 refRules 表达式（支持 LENGTH/REGEX/>=/<=/==/in）
func validateAttrRules(agg map[string]any, body map[string]any) []string {
	var errs []string
	attrs, _ := agg["attributes"].([]any)
	for _, a := range attrs {
		am, _ := a.(map[string]any)
		if am == nil { continue }
		name, _ := am["name"].(string)
		rules, _ := am["refRules"].([]any)
		if len(rules) == 0 { continue }
		val, exists := body[name]
		if !exists || val == nil { continue }
		for _, r := range rules {
			rm, _ := r.(map[string]any)
			if rm == nil { continue }
			expr, _ := rm["expression"].(string)
			if expr == "" { continue }
			if !evalRule(expr, val) {
				msg, _ := rm["violationMessage"].(string)
				if msg == "" { msg = expr }
				errs = append(errs, fmt.Sprintf("%s: %s", name, msg))
			}
		}
	}
	return errs
}

// evalRule 安全求值（白名单函数，无 eval）
func evalRule(expr string, val any) bool {
	// 转换 value 为可比较形式
	vStr, _ := val.(string)
	vNum := 0.0
	fmt.Sscanf(fmt.Sprintf("%v", val), "%f", &vNum)

	env := map[string]any{
		"value":  val,
		"LENGTH": func(s string) int { return len(s) },
		"REGEX":  func(s, pat string) bool { ok, _ := regexp.MatchString(pat, s); return ok },
	}

	// 常用模式硬编码求值（避免引脚本引擎）
	expr = strings.TrimSpace(expr)

	// LENGTH(value) op N
	if strings.HasPrefix(expr, "LENGTH(value)") {
		rest := strings.TrimSpace(expr[len("LENGTH(value)"):])
		var n int
		if _, err := fmt.Sscanf(rest, "<= %d", &n); err == nil {
			if s, ok := val.(string); ok { return len(s) <= n }
		}
		if _, err := fmt.Sscanf(rest, ">= %d", &n); err == nil {
			if s, ok := val.(string); ok { return len(s) >= n }
		}
		if _, err := fmt.Sscanf(rest, "< %d", &n); err == nil {
			if s, ok := val.(string); ok { return len(s) < n }
		}
		if _, err := fmt.Sscanf(rest, "> %d", &n); err == nil {
			if s, ok := val.(string); ok { return len(s) > n }
		}
		return true
	}

	// REGEX(value, 'pattern') [or REGEX(value, 'pattern2')]
	if strings.Contains(expr, "REGEX(value") {
		// 按 or 分割多个 REGEX
		parts := strings.Split(expr, " or ")
		for _, part := range parts {
			part = strings.TrimSpace(part)
			if !strings.HasPrefix(part, "REGEX(value") { continue }
			start := strings.Index(part, "'")
			end := strings.LastIndex(part, "'")
			if start >= 0 && end > start {
				pat := part[start+1:end]
				// YAML 转义：\d → \d
				pat = strings.ReplaceAll(pat, string(rune(92))+string(rune(92)), string(rune(92)))
				if ok, _ := regexp.MatchString(pat, vStr); ok {
					return true
				}
			}
		}
		return false
	}

	// value >= N / value <= N / value > N / value < N
	for _, op := range []string{"<=", ">=", "<", ">", "==", "!="} {
		if strings.HasPrefix(expr, "value "+op) {
			var n float64
			if _, err := fmt.Sscanf(strings.TrimSpace(expr[len("value "+op):]), "%f", &n); err == nil {
				switch op {
				case "<=": return vNum <= n
				case ">=": return vNum >= n
				case "<":  return vNum < n
				case ">":  return vNum > n
				case "==": return vNum == n
				case "!=": return vNum != n
				}
			}
		}
	}

	// value in [...]
	if strings.HasPrefix(expr, "value in") {
		start := strings.Index(expr, "[")
		end := strings.Index(expr, "]")
		if start >= 0 && end > start {
			items := strings.Split(expr[start+1:end], ",")
			for _, it := range items {
				it = strings.Trim(strings.TrimSpace(it), "'\"")
				if it == vStr { return true }
			}
			return false
		}
	}

	// value % N == 0
	if strings.Contains(expr, "%") && strings.Contains(expr, "==") {
		var n int
		if _, err := fmt.Sscanf(strings.TrimSpace(expr), "value %% %d == 0", &n); err == nil && n > 0 {
			return int(vNum) % n == 0
		}
	}

	_ = env // 保留扩展
	return true // 不认识的表达式不阻断
}

func aliasOf(agg map[string]any) string {
	if a, ok := agg["alias"].(string); ok { return a }
	if n, ok := agg["name"].(string); ok { return n }
	return "unknown"
}
