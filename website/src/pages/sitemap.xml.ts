import { GetServerSideProps } from 'next'

const BASE_URL = 'https://www.imrabo.com'

// Helper function to generate the XML sitemap
function generateSitemap(pages: { slug: string; lastmod?: string; priority?: string }[]) {
  return `<?xml version="1.0" encoding="UTF-8"?>
<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">
  ${pages
    .map(page => {
      const path = page.slug === '/' ? '' : `/${page.slug}`
      const lastmod = page.lastmod ? `<lastmod>${page.lastmod}</lastmod>` : ''
      const priority = page.priority ? `<priority>${page.priority}</priority>` : '<priority>0.5</priority>'

      return `
  <url>
    <loc>${BASE_URL}${path}</loc>
    ${lastmod}
    ${priority}
  </url>`
    })
    .join('')}
</urlset>`
}

export const getServerSideProps: GetServerSideProps = async ({ res }) => {
  // Define your pages and additional info
  const pages = [
    { slug: '/', lastmod: '2025-05-01', priority: '1.0' }, // Homepage with highest priority
    { slug: 'about-us', lastmod: '2025-04-29', priority: '0.8' },
    { slug: 'contact-us', lastmod: '2025-04-29', priority: '0.7' },
    { slug: 'careers', lastmod: '2025-04-28', priority: '0.6' },
    { slug: 'pricing', lastmod: '2025-04-27', priority: '0.6' },
    { slug: 'privacy-policy', lastmod: '2025-04-26', priority: '0.5' },
    { slug: 'terms-of-service', lastmod: '2025-04-25', priority: '0.5' },
  ]

  // Generate the sitemap XML
  const sitemap = generateSitemap(pages)

  // Set the response header for XML content
  res.setHeader('Content-Type', 'text/xml')
  res.write(sitemap)
  res.end()

  return {
    props: {},
  }
}

export default function Sitemap() {
  return null
}
