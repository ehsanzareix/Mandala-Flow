import { useRef, useState, useEffect } from "react"
import { useFrame } from "@react-three/fiber"
import * as THREE from "three"
import fragmentShader from "../shaders/fragment.glsl"
import vertexShader from "../shaders/vertex.glsl"

export function GeometricPattern() {
  const meshRef = useRef<THREE.Mesh>(null)
  const [resolution] = useState(new THREE.Vector2(window.innerWidth, window.innerHeight))
  const uniforms = useRef({
    time: { value: 0 },
    resolution: { value: resolution }
  })

  useEffect(() => {
    const handleResize = () => {
      const w = window.innerWidth
      const h = window.innerHeight
      uniforms.current.resolution.value.set(w, h)
    }
    window.addEventListener('resize', handleResize)
    return () => window.removeEventListener('resize', handleResize)
  }, [])

  useFrame(({ clock }) => {
    uniforms.current.time.value = clock.getElapsedTime() * 0.5
  })

  return (
    <mesh ref={meshRef}>
      <planeGeometry args={[4, 4]} />
      <shaderMaterial
        uniforms={uniforms.current}
        vertexShader={vertexShader}
        fragmentShader={fragmentShader}
      />
    </mesh>
  )
}

