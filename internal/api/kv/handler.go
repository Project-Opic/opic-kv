// Package kv —— opic-kv 业务域通用查询控制器（v1：只读）。
// 从本体注册表(M1)动态发现聚合根 → 通用列表/详情/Schema。
package kv

import (
	"fmt"
	"sort"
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
	if _, ok := reg.Aggregates[alias]; !ok {
		// 尝试大小写不敏感匹配
		found := false
	 for k := range reg.Aggregates {
			if strings.EqualFold(k, alias) {
				alias = k
				found = true
				break
			}
		}
		if !found {
			common.FailJSON(c, fmt.Errorf("未知聚合根: %s", alias))
			return
		}
	}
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
	row, err := store.QueryByIDKV(tableName(alias), id)
	if err != nil {
		common.FailJSON(c, err)
		return
	}
	common.OKJSON(c, row, "")
}

// Schema GET /api/kv/schema 返回 M1 聚合根清单 + 字典
func Schema(c *gin.Context) {
	aggKeys := make([]string, 0, len(reg.Aggregates))
	for k := range reg.Aggregates {
		aggKeys = append(aggKeys, k)
	}
	sort.Strings(aggKeys)
	aggs := []map[string]any{}
	for _, k := range aggKeys {
		aggs = append(aggs, reg.Aggregates[k])
	}
	dictKeys := make([]string, 0, len(reg.DataDictionaries))
	for k := range reg.DataDictionaries {
		dictKeys = append(dictKeys, k)
	}
	sort.Strings(dictKeys)
	dicts := []map[string]any{}
	for _, k := range dictKeys {
		dicts = append(dicts, reg.DataDictionaries[k])
	}
	common.OKJSON(c, gin.H{"aggregates": aggs, "dictionaries": dicts}, "")
}
