import { Badge, Card, XPBar } from '../components/ui'
import { sampleLeaders } from '../data/mock/posts'
import { useAuth } from '../features/auth/AuthContext'
import { useFeed } from '../features/feed/FeedContext'

/** Illustrative values only. The final scoring policy has not been approved. */
// Progress page (/app/progress): level, quests, badges, XP history, sample leaderboard. Point values are illustrative.
export default function Progress() {
  const { user } = useAuth(); const { xp, xpEvents, posts, comments, accepted } = useFeed()
  // Every 100 XP is one level.
  const level = Math.floor(xp / 100) + 1
  const me = user?.name ?? ''
  const myPosts = posts.filter((p) => p.author === me).length, myReplies = comments.filter((c) => c.author === me).length
  // Quest list; `done` is calculated from the user's real actions.
  const quests = [
    { name: 'Start a conversation', hint: 'Post once in a Coffee Space', done: myPosts >= 1 },
    { name: 'Help someone', hint: 'Write 2 substantive replies', done: myReplies >= 2 },
    { name: 'Accept good advice', hint: 'Accept an answer on your own post', done: accepted.size >= 1 },
  ]
  // Badge list; `on` is calculated from actions.
  const badges = [
    { name: 'First brew', on: myPosts >= 1, how: 'Publish your first post' },
    { name: 'Helper', on: myReplies >= 1, how: 'Write your first reply' },
    { name: 'Regular', on: (user?.spaces.length ?? 0) >= 3, how: 'Join 3 Coffee Spaces' },
  ]
  // Leaderboard = sample people + you, sorted by XP.
  const bonus: Record<string, number> = {}
  comments.filter((c) => accepted.has(c.id)).forEach((c) => { bonus[c.author] = (bonus[c.author] ?? 0) + 20 })
  const known = sampleLeaders.map((l) => ({ ...l, xp: l.xp + (bonus[l.name] ?? 0) }))
  const extra = Object.keys(bonus).filter((n) => !sampleLeaders.some((l) => l.name === n)).map((n) => ({ name: n, xp: bonus[n] }))
  const board = [...known, ...extra, { name: `${me} (you)`, xp }].sort((a, b) => b.xp - a.xp)
  return <>
    <h1 className="text-2xl font-semibold">Your progress</h1>
    <p className="-mt-2 text-sm text-muted">Sample point values. They show how rewards could work, not a final scoring policy.</p>
    <Card className="p-5"><XPBar level={level} xp={xp % 100} nextLevelXp={100} /><p className="mt-3 text-sm text-muted">{xp} XP total · Coffee Coins wallet: {Math.floor(xp / 10)} (illustrative)</p></Card>
    <Card className="p-5"><h2 className="font-heading font-semibold">Reputation</h2><p className="mt-1 text-sm text-muted">Separate from XP. It grows only when other members accept your advice or rate your answers as helpful, so posting more can't raise it. No reputation earned yet.</p></Card>
    <Card className="p-5"><h2 className="font-heading font-semibold">Quests</h2><ul className="mt-3 space-y-2 text-sm">{quests.map((q) => <li key={q.name} className="flex items-center justify-between gap-3"><span><span className="font-medium">{q.name}</span><br /><span className="text-muted">{q.hint}</span></span><Badge tone={q.done ? 'success' : 'neutral'}>{q.done ? 'Done' : 'In progress'}</Badge></li>)}</ul></Card>
    <Card className="p-5"><h2 className="font-heading font-semibold">Badges</h2><ul className="mt-3 grid gap-2 sm:grid-cols-3">{badges.map((b) => <li key={b.name} className={`rounded-control border p-3 text-sm ${b.on ? 'border-primary bg-surface' : 'border-border text-muted'}`}><span className="font-medium">{b.name}</span><br />{b.on ? 'Earned' : b.how}</li>)}</ul></Card>
    <Card className="p-5"><h2 className="font-heading font-semibold">XP history</h2>
      {xpEvents.length ? <ul className="mt-3 space-y-1.5 text-sm">{xpEvents.map((e) => <li key={e.key} className="flex justify-between gap-3"><span>{e.reason}</span><Badge tone="xp">+{e.amount} XP</Badge></li>)}</ul> : <p className="mt-2 text-sm text-muted">No XP yet. Post or write a helpful reply to earn your first points. Short, repeated or duplicate replies earn nothing.</p>}</Card>
    <Card className="p-5"><h2 className="font-heading font-semibold">Leaderboard (sample)</h2><ol className="mt-3 space-y-1.5 text-sm">{board.map((l, i) => <li key={l.name} className="flex justify-between"><span>{i + 1}. {l.name}</span><span className="text-muted">{l.xp} XP</span></li>)}</ol></Card>
  </>
}
