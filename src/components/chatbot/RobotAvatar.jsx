export function RobotAvatar({ size = 36 }) {
  return (
    <svg
      width={size}
      height={size}
      viewBox="0 0 36 36"
      fill="none"
      xmlns="http://www.w3.org/2000/svg"
      aria-hidden="true"
    >
      {/* Antenna */}
      <line x1="18" y1="6" x2="18" y2="10" stroke="#7ec4ca" strokeWidth="1.5" strokeLinecap="round" />
      <circle cx="18" cy="4.5" r="2.5" fill="#46a5ae" />
      {/* Head */}
      <rect x="6" y="10" width="24" height="19" rx="5" fill="#afdde0" />
      {/* Visor */}
      <rect x="9" y="14" width="18" height="8" rx="3" fill="#186d79" />
      {/* Eyes */}
      <circle cx="13.5" cy="18" r="2.2" fill="#7ec4ca" />
      <circle cx="22.5" cy="18" r="2.2" fill="#7ec4ca" />
      {/* Eye shine */}
      <circle cx="14.2" cy="17.2" r="0.8" fill="white" opacity="0.85" />
      <circle cx="23.2" cy="17.2" r="0.8" fill="white" opacity="0.85" />
      {/* Mouth */}
      <rect x="13" y="23.5" width="10" height="2.5" rx="1.25" fill="#186d79" />
      {/* Side ears */}
      <rect x="2" y="17" width="4" height="6" rx="2" fill="#7ec4ca" />
      <rect x="30" y="17" width="4" height="6" rx="2" fill="#7ec4ca" />
    </svg>
  )
}

/** The small round picture beside each reply. */
export function ReplyAvatar() {
  return (
    <div
      className="flex size-7 shrink-0 items-center justify-center rounded-full"
      style={{ background: "linear-gradient(135deg,#258893,#186d79)" }}
    >
      <RobotAvatar size={18} />
    </div>
  )
}
