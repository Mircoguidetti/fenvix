import { useState, lazy, Suspense } from 'react'
const Extra = lazy(() => import('./Extra.jsx'))
export default function App() {
  const [n, setN] = useState(0)
  const [show, setShow] = useState(false)
  return (
    <div className="p-8">
      <h1 id="title" className="text-3xl font-bold text-blue-600">App di prova</h1>
      <button id="inc" className="mt-4 px-4 py-2 bg-blue-500 text-white rounded" onClick={() => setN(n + 1)}>Cliccato {n}</button>
      <button id="lazy" className="ml-2 px-4 py-2 bg-gray-500 text-white rounded" onClick={() => setShow(true)}>Apri pagina extra</button>
      {show && <Suspense fallback={<p id="loading">Caricamento...</p>}><Extra /></Suspense>}
    </div>
  )
}
