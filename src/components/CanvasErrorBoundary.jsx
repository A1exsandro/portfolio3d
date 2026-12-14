import { Component } from 'react'

// A <Canvas> throws when the browser cannot create a WebGL context (GPU
// disabled or crashed). Without a boundary that error unmounts the whole page.
class CanvasErrorBoundary extends Component {
  state = { hasError: false }

  static getDerivedStateFromError() {
    return { hasError: true }
  }

  render() {
    return this.state.hasError ? this.props.fallback ?? null : this.props.children
  }
}

export default CanvasErrorBoundary
