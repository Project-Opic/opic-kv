// KV 存储管理页（v1：简单列表 + 新增弹窗）
import { useEffect, useState } from 'react'
import { Table, Button, Modal, Form, Input, Select, message, Space } from 'antd'
import { PlusOutlined, ReloadOutlined } from '@ant-design/icons'
import axios from 'axios'

const API = '/api/kv'

interface KVItem { [key: string]: any }

function KVPage({ alias, title, pkCol }: { alias: string; title: string; pkCol: string }) {
  const [data, setData] = useState<KVItem[]>([])
  const [loading, setLoading] = useState(false)
  const [modalOpen, setModalOpen] = useState(false)
  const [schema, setSchema] = useState<any>(null)
  const [form] = Form.useForm()

  const load = async () => {
    setLoading(true)
    try {
      const r = await axios.get(`${API}/${alias}`)
      setData(r.data?.data?.list || [])
    } catch { message.error('加载失败') }
    setLoading(false)
  }

  const loadSchema = async () => {
    try {
      const r = await axios.get(`${API}/schema`)
      const agg = (r.data?.data?.aggregates || []).find((a: any) =>
        (a.alias || '').toLowerCase() === alias.toLowerCase())
      setSchema(agg)
    } catch {}
  }

  useEffect(() => { load(); loadSchema() }, [alias])

  const attrs = schema?.attributes?.filter((a: any) =>
    !['createdBy','createdAt','updatedBy','updatedAt'].includes(a.name)) || []

  const cols = attrs.map((a: any) => ({
    title: a.label || a.name,
    dataIndex: a.name.toLowerCase(),
    key: a.name,
    ellipsis: true,
  }))

  const handleCreate = async (vals: any) => {
    try {
      const r = await axios.post(`${API}/${alias}`, vals)
      if (r.data?.returnInfo?.returnCode === 'SUC0000') {
        message.success(`录入成功：${r.data.data?.id || ''}`)
        setModalOpen(false)
        form.resetFields()
        load()
      } else {
        message.error(r.data?.returnInfo?.errorMsg || '失败')
      }
    } catch { message.error('网络错误') }
  }

  return (
    <div style={{ padding: 24 }}>
      <Space style={{ marginBottom: 16 }}>
        <h2 style={{ margin: 0 }}>{title}</h2>
        <Button icon={<ReloadOutlined />} onClick={load}>刷新</Button>
        <Button type="primary" icon={<PlusOutlined />} onClick={() => setModalOpen(true)}>新增</Button>
      </Space>
      <Table columns={cols} dataSource={data} rowKey={(r) => r[pkCol.toLowerCase()]}
        loading={loading} pagination={{ pageSize: 20 }} size="middle" />
      <Modal title={`新增${title}`} open={modalOpen} onCancel={() => setModalOpen(false)}
        onOk={() => form.submit()} width={640}>
        <Form form={form} onFinish={handleCreate} layout="vertical">
          {attrs.filter((a: any) => !a.isPK).map((a: any) => (
            <Form.Item key={a.name} name={a.name} label={a.label || a.name}
              rules={a.required ? [{ required: true, message: `请填写${a.label}` }] : []}>
              {a.type === 'DictionaryRef' ? (
                <Select options={(a.dictionaryItems || []).map((i: any) => ({ label: i.label, value: i.code }))} placeholder="请选择" />
              ) : a.type === 'AggregateRootRef' ? (
                <Input placeholder="引用 ID" />
              ) : a.type === 'Boolean' ? (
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

export const KVTenant = () => <KVPage alias="Tenant" title="租户列表" pkCol="tenantNo" />
export const KVNamespace = () => <KVPage alias="KVNamespace" title="命名空间" pkCol="nsNo" />
export const KVPolicy = () => <KVPage alias="LifecyclePolicy" title="生命周期策略" pkCol="policyNo" />
export const KVChannel = () => <KVPage alias="ComputeChannel" title="算力通道" pkCol="channelNo" />
export const KVPool = () => <KVPage alias="StoragePool" title="存储池" pkCol="poolNo" />
