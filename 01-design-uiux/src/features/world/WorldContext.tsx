import { createContext, useContext, useEffect, useState, type ReactNode } from 'react'
import { rooms, seedIdeas, seedMessages, type Idea, type Message } from '../../data/mock/world'
import { useAuth } from '../auth/AuthContext'

// What this account did in Coffee World: rooms and events joined, messages and ideas written, challenge steps completed.
// Saved in this browser only (prototype storage); a backend would replace the load/save lines.
interface Store { rooms: string[]; events: string[]; messages: Message[]; ideas: Idea[]; steps: Record<string, number> }
const EMPTY: Store = { rooms: [], events: [], messages: [], ideas: [], steps: {} }
interface World {
  joinedRooms: Set<string>; registeredEvents: Set<string>; messages: Message[]; ideas: Idea[]; steps: Record<string, number>
  toggleRoom: (id: string) => void; toggleEvent: (id: string) => void
  addMessage: (thread: string, text: string) => void; addIdea: (roomId: string, title: string, body: string) => void
  completeStep: (roomId: string, max: number) => void
}
const Ctx = createContext<World | null>(null)
export const useWorld = () => { const c = useContext(Ctx); if (!c) throw new Error('useWorld outside WorldProvider'); return c }
const flip = (list: string[], id: string) => (list.includes(id) ? list.filter((x) => x !== id) : [...list, id])

export function WorldProvider({ children }: { children: ReactNode }) {
  const { user } = useAuth()
  const key = `cc-demo-world-${user?.email}`
  const [s, setS] = useState<Store>(() => { try { return { ...EMPTY, ...JSON.parse(localStorage.getItem(key) ?? '{}') } } catch { return EMPTY } })
  useEffect(() => { try { localStorage.setItem(key, JSON.stringify(s)) } catch { /* storage unavailable */ } }, [key, s])

  // A full room cannot be joined (leaving is always allowed).
  const toggleRoom = (id: string) => setS((c) => {
    const room = rooms.find((r) => r.id === id)
    return !room || (!c.rooms.includes(id) && room.count >= room.capacity) ? c : { ...c, rooms: flip(c.rooms, id) }
  })
  const toggleEvent = (id: string) => setS((c) => ({ ...c, events: flip(c.events, id) }))
  const addMessage: World['addMessage'] = (thread, text) => setS((c) => ({ ...c, messages: [...c.messages, { id: `m${Date.now()}`, thread, authorId: 'me', text, at: Date.now() }] }))
  const addIdea: World['addIdea'] = (roomId, title, body) => setS((c) => ({ ...c, ideas: [{ id: `x${Date.now()}`, roomId, authorId: 'me', title, body }, ...c.ideas] }))
  const completeStep: World['completeStep'] = (roomId, max) => setS((c) => ({ ...c, steps: { ...c.steps, [roomId]: Math.min(max, (c.steps[roomId] ?? 0) + 1) } }))

  return <Ctx.Provider value={{ joinedRooms: new Set(s.rooms), registeredEvents: new Set(s.events), messages: [...seedMessages, ...s.messages], ideas: [...s.ideas, ...seedIdeas], steps: s.steps, toggleRoom, toggleEvent, addMessage, addIdea, completeStep }}>{children}</Ctx.Provider>
}
