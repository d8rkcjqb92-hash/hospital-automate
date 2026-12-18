import { Link } from "react-router-dom"
import { useLanguage } from "../assets/context/LanguageContext.jsx"

// Shown for any address the app has no page for, so a mistyped link is never an empty screen.
// The address itself is not repeated on the page.
function NotFound() {
  const { t } = useLanguage()
  return (
    <main className="mx-auto flex min-h-[60vh] max-w-lg flex-col items-center justify-center gap-4 px-6 text-center">
      <h1 className="text-2xl font-bold text-ink-900">{t("Page not found")}</h1>
      <p className="text-ink-500">{t("The page you opened does not exist or has moved.")}</p>
      <Link to="/" className="rounded-lg bg-blue-600 px-5 py-2.5 text-white hover:bg-blue-700">
        {t("Go to the home page")}
      </Link>
    </main>
  )
}

export default NotFound
