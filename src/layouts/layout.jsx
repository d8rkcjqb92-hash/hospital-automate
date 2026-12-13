import { Suspense, useEffect } from "react"
import { Outlet, useLocation } from "react-router-dom"
import Navbar from "../components/Navbar"
import Sidebar from "../components/Sidebar"
import Breadcrumbs, { ShellBreadcrumbsProvider } from "../components/Breadcrumbs.jsx"
import { PageLoading } from "../components/LoadingSpinner.jsx"
import ErrorBoundary from "../components/ErrorBoundary.jsx"
import { useSidebar } from "../assets/context/SidebarContext.jsx"
import { useLanguage } from "../assets/context/LanguageContext.jsx"
import { findNavItem } from "../config/navigation.js"
import HospitalChatbot from "../components/chatbot/HospitalChatbot.jsx"

function Layout() {
  const { isSidebarOpen } = useSidebar()
  const { t } = useLanguage()
  const location = useLocation()

  // Keep the browser tab title in step with the current module.
  useEffect(() => {
    const match = findNavItem(location.pathname)
    document.title = match ? `${t(match.item.label)} · HMS` : "HMS — Hospital Management"
  }, [location.pathname, t])

  return (
    <div className="min-h-screen" style={{ "--sidebar-w": isSidebarOpen ? "13.5rem" : "6rem" }}>
      <a
        href="#main-content"
        className="sr-only focus:not-sr-only focus:fixed focus:left-4 focus:top-3 focus:z-[80] focus:rounded-lg focus:bg-brand-700 focus:px-4 focus:py-2 focus:text-sm focus:font-medium focus:text-white"
      >
        {t("Skip to main content")}
      </a>

      <Sidebar />

      <div className={`flex min-h-screen flex-col transition-[padding] duration-200 ${isSidebarOpen ? "lg:pl-[13.5rem]" : "lg:pl-24"}`}>
        <Navbar />
        <main id="main-content" tabIndex={-1} className="hms-surface-dark hms-page-dark flex-1 px-4 py-5 outline-none sm:px-6 sm:py-6 lg:px-8">
          <div className="mx-auto w-full max-w-[1600px] min-w-0">
            <ShellBreadcrumbsProvider>
              <Breadcrumbs />
              <ErrorBoundary resetKey={location.pathname}>
                <Suspense fallback={<PageLoading />}>
                  <Outlet />
                </Suspense>
              </ErrorBoundary>
            </ShellBreadcrumbsProvider>
          </div>
        </main>
      </div>
      <HospitalChatbot />
    </div>
  )
}

export default Layout
