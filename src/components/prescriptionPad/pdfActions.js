// Preview, download and print of the server-built PDF. The PDF is fetched
// through the authenticated API and only ever lives in a blob URL here.

export function downloadBlob(blob, filename) {
  const url = URL.createObjectURL(blob)
  const link = document.createElement("a")
  link.href = url
  link.download = filename
  document.body.appendChild(link)
  link.click()
  link.remove()
  setTimeout(() => URL.revokeObjectURL(url), 30000)
}

// Browser print: load the PDF in an invisible frame and print it; where the
// browser cannot print a frame, open it in a tab so the PDF viewer can.
export function printBlob(blob) {
  const url = URL.createObjectURL(blob)
  const frame = document.createElement("iframe")
  frame.style.cssText = "position:fixed;right:0;bottom:0;width:0;height:0;border:0"
  frame.src = url
  frame.onload = () => {
    try {
      frame.contentWindow.focus()
      frame.contentWindow.print()
    } catch {
      window.open(url, "_blank", "noopener")
    }
    setTimeout(() => {
      frame.remove()
      URL.revokeObjectURL(url)
    }, 60000)
  }
  document.body.appendChild(frame)
}

export const pdfFilename = (prescriptionId) => `prescription-HRX-${prescriptionId}.pdf`
