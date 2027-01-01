// KV 存储管理页（v1：列表 + 新增弹窗）
import { useEffect, useState } from 'react'
import { Table, Button, Modal, Form, Input, Select, message, Space } from 'antd'
import { PlusOutlined, ReloadOutlined } from '@ant-design/icons'
import { http } from '../../api/request'

const API = '/api/kv'

function KVPage({ alias, title }: { alias: string; title: string }) {
  const [data, setData] = useState<any[]>([])
  const [loading, setLoading] = useState(false)
  const [modalOpen, setModalOpen] = useState(false)
  const [schema, setSchema] = useState<any>(null)
  const [form] = Form.useForm()

  const load = async () => {
    setLoading(true)
    try {
      // http.get 已解包为 returnInfo/data 结构
      const d: any = await http.get(`${API}/${alias}`, { page: 1, size: 20 })
      setData(d?.list || [])
    } catch { message.error('加载失败') }
    setLoading(false)
  }

  const loadSchema = async () => {
    try {
      const d: any = await http.get(`${API}/schema`)
      const agg = (d?.aggregates || []).find((a: any) =>
        (a.alias || '').toLowerCase() === alias.toLowerCase())
      setSchema(agg)
    } catch {}
  }

  useEffect(() => { load(); loadSchema() }, [alias])

  const attrs = (schema?.attributes || []).filter((a: any) =>
    !['createdBy','createdAt','updatedBy','updatedAt'].includes(a.name)) || []

  const cols = attrs.map((a: any) => ({
    title: a.label || a.name,
    dataIndex: a.name.toLowerCase(),
    key: a.name,
    ellipsis: true,
  }))

  const handleCreate = async (vals: any) => {
    try {
      const d: any = await http.post(`${API}/${alias}`, vals)
      if (d?.id) {
        message.success(`录入成功：${d.id}`)
        setModalOpen(false)
        form.resetFields()
        load()
      } else {
        message.error('失败')
      }
    } catch (e: any) {
      message.error(e?.message || '网络错误')
    }
  }

  return (
    <div style={{ padding: 24 }}>
      <Space style={{ marginBottom: 16 }}>
        <h2 style={{ margin: 0 }}>{title}</h2>
        <Button icon={<ReloadOutlined />} onClick={load}>刷新</Button>
        <Button type="primary" icon={<PlusOutlined />} onClick={() => setModalOpen(true)}>新增</Button>
      </Space>
      <Table columns={cols} dataSource={data} rowKey={(_r, i) => String(i)}
        loading={loading} pagination={{ pageSize: 20 }} size="middle" />
      <Modal title={`新增${title}`} open={modalOpen} onCancel={() => setModalOpen(false)}
        onOk={() => form.submit()} width={640} destroyOnClose>
        <Form form={form} onFinish={handleCreate} layout="vertical">
          {attrs.filter((a: any) => !(a.unique && a.required)).map((a: any) => (
            <Form.Item key={a.name} name={a.name} label={a.label || a.name}
              rules={a.required ? [{ required: true, message: `请填写${a.label}` }] : []}>
              {a.type === 'Boolean' ? (
                <Select options={[{label:'是',value:true},{label:'否',value:false}]} />
              ) : (
                <Input placeholder={a.label || a.name} />
              )}
            </Form.Item>
          ))}
        </Form>
      </Modal>
    </div>
  )
}

export const KVTenant = () => <KVPage alias="Tenant" title="租户列表" />
export const KVNamespace = () => <KVPage alias="KVNamespace" title="命名空间" />
export const KVPolicy = () => <KVPage alias="LifecyclePolicy" title="生命周期策略" />
export const KVChannel = () => <KVPage alias="ComputeChannel" title="算力通道" />
export const KVPool = () => <KVPage alias="StoragePool" title="存储池" />
