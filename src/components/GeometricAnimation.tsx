import { Canvas } from "@react-three/fiber"
import { GeometricPattern } from "./GeometricPattern"

const canvasStyle = {
  position: "fixed" as const,
  top: 0,
  left: 0,
  width: "100vw",
  height: "100vh",
  touchAction: "none" as const
}

export default function GeometricAnimation() {
  return (
    <Canvas
      style={canvasStyle}
      camera={{ position: [0, 0, 1], fov: 90 }}
      gl={{ antialias: true, alpha: false, preserveDrawingBuffer: true }}
      dpr={window.devicePixelRatio}
    >
      <GeometricPattern />
    </Canvas>
  )
}
