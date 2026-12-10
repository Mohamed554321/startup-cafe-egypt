import { createContext, useContext, useEffect, useState, type ReactNode } from 'react'
import { seedComments, seedPosts, type Comment, type Post } from '../../data/mock/posts'
import { useAuth } from '../auth/AuthContext'

export interface XPEvent { key: string; reason: string; amount: number }
export const DEMO_AUTHOR = 'Sample member (demo)'

// Everything the user created or changed. Saved in this browser, one copy per account.
// This is prototype storage only; a real backend would replace the load/save lines below.
interface Store { posts: Post[]; comments: Comment[]; marked: string[]; accepted: string[]; xpEvents: XPEvent[] }
const EMPTY: Store = { posts: [], comments: [], marked: [], accepted: [], xpEvents: [] }

interface Feed {
  posts: Post[]; comments: Comment[]; marked: Set<string>; accepted: Set<string>; xpEvents: XPEvent[]; xp: number
  addPost: (p: Omit<Post, 'id' | 'helpful'>) => boolean
  addComment: (postId: string, body: string, parentId?: string) => boolean
  addDemoReply: (postId: string) => void
  toggleHelpful: (id: string) => void
  acceptComment: (id: string) => void
}
const Ctx = createContext<Feed | null>(null)
export const useFeed = () => { const c = useContext(Ctx); if (!c) throw new Error('useFeed outside FeedProvider'); return c }
const COMMENT_XP_CAP = 5 // spam guard: only the first 5 qualifying replies earn XP

// XP is added once per unique key, so the same action can never be rewarded twice.
const award = (s: Store, key: string, reason: string, amount: number) => (s.xpEvents.some((e) => e.key === key) ? s.xpEvents : [{ key, reason, amount }, ...s.xpEvents])

export function FeedProvider({ children }: { children: ReactNode }) {
  const { user } = useAuth()
  const key = `cc-demo-feed-${user?.email}`
  const [s, setS] = useState<Store>(() => { try { return { ...EMPTY, ...JSON.parse(localStorage.getItem(key) ?? '{}') } } catch { return EMPTY } })
  useEffect(() => { try { localStorage.setItem(key, JSON.stringify(s)) } catch { /* storage unavailable */ } }, [key, s])

  // Sample data plus whatever this account added. Helpful counts include this account's own mark.
  const marked = new Set(s.marked), accepted = new Set(s.accepted)
  const posts = [...s.posts, ...seedPosts.map((p) => ({ ...p, helpful: p.helpful + (marked.has(p.id) ? 1 : 0) }))]
  const comments = [...seedComments, ...s.comments]
  const xp = s.xpEvents.reduce((t, e) => t + e.amount, 0)

  const addPost: Feed['addPost'] = (p) => {
    if (posts.some((x) => x.author === p.author && x.title.toLowerCase() === p.title.toLowerCase())) return false
    setS((c) => ({ ...c, posts: [{ ...p, id: `u${Date.now()}`, helpful: 0 }, ...c.posts], xpEvents: award(c, `post:${p.title.toLowerCase()}`, `Posted "${p.title}" in a Coffee Space`, 5) }))
    return true
  }
  const addComment: Feed['addComment'] = (postId, body, parentId) => {
    if (!user || comments.some((c) => c.postId === postId && c.author === user.name && c.body === body)) return false
    const earns = body.length >= 30 && comments.filter((c) => c.author === user.name).length < COMMENT_XP_CAP
    setS((c) => ({ ...c, comments: [...c.comments, { id: `k${Date.now()}`, postId, parentId, author: user.name, body }], xpEvents: earns ? award(c, `comment:${postId}:${body}`, 'Posted a substantive reply', 3) : c.xpEvents }))
    return true
  }
  // Prototype aid: there are no other real users, so this adds ONE clearly labelled sample reply to your own post.
  const addDemoReply: Feed['addDemoReply'] = (postId) => {
    if (comments.some((c) => c.postId === postId && c.author === DEMO_AUTHOR)) return
    setS((c) => ({ ...c, comments: [...c.comments, { id: `d${Date.now()}`, postId, author: DEMO_AUTHOR, body: 'Demo reply: describe who has this problem and how you know, then test it with five of them this week.' }] }))
  }
  // You cannot mark your own post helpful (ids starting with "u" are posts created by this account).
  const toggleHelpful = (id: string) => { if (!id.startsWith('u')) setS((c) => ({ ...c, marked: c.marked.includes(id) ? c.marked.filter((m) => m !== id) : [...c.marked, id] })) }
  const acceptComment = (id: string) => setS((c) => ({ ...c, accepted: c.accepted.includes(id) ? c.accepted : [...c.accepted, id] }))

  return <Ctx.Provider value={{ posts, comments, marked, accepted, xpEvents: s.xpEvents, xp, addPost, addComment, addDemoReply, toggleHelpful, acceptComment }}>{children}</Ctx.Provider>
}
