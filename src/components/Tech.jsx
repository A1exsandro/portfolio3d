import CanvasErrorBoundary from "./CanvasErrorBoundary"
import  BallCanvas from "./Ball"
import { SectionWrapper } from "../hoc"
import { technologies } from "../constants"

const Tech = () => {
  return (
    <div className="flex flex-row flex-wrap justify-center gap-2">
      {technologies.map((technology) => (
        <div className="w-28 h-28" key={technology.name}>
          <CanvasErrorBoundary
            fallback={
              <img
                src={technology.icon}
                alt={technology.name}
                className="w-full h-full object-contain p-5"
              />
            }
          >
            <BallCanvas icon={technology.icon} />
          </CanvasErrorBoundary>
        </div>
      ))}
    </div>
  )
}

export default SectionWrapper(Tech, '')
