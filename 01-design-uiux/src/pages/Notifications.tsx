import { useState } from 'react'
import { Button, Card } from '../components/ui'
import { sampleNotifications } from '../data/mock/posts'

// Sample notifications (/app/notifications) with a Mark all read button. Read state is not saved.
export default function Notifications() {
  const [read, setRead] = useState<Set<string>>(new Set())
  return <>
    <div className="flex items-center justify-between"><h1 className="text-2xl font-semibold">Notifications</h1>
      <Button variant="ghost" disabled={read.size === sampleNotifications.length} onClick={() => setRead(new Set(sampleNotifications.map((n) => n.id)))}>Mark all read</Button></div>
    <p className="-mt-2 text-sm text-muted">Sample notifications. Real alerts need a backend.</p>
    <ul className="space-y-2">{sampleNotifications.map((n) => <li key={n.id}><Card className={`p-4 text-sm ${read.has(n.id) ? 'text-muted' : 'font-medium'}`}>{n.text}</Card></li>)}</ul></>
}
