// src/lib/structuredData.ts

export const faqSchema = {
    "@context": "https://schema.org",
    "@type": "FAQPage",
    "mainEntity": [
      {
        "@type": "Question",
        "name": "What is Imrabo?",
        "acceptedAnswer": {
          "@type": "Answer",
          "text": "Imrabo is a platform for AI & IoT automation."
        }
      },
      {
        "@type": "Question",
        "name": "How does Imrabo integrate AI and IoT?",
        "acceptedAnswer": {
          "@type": "Answer",
          "text": "It connects smart devices with real-time AI to automate complex workflows."
        }
      }
    ]
  };
  
  export const breadcrumbSchema = {
    "@context": "https://schema.org",
    "@type": "BreadcrumbList",
    "itemListElement": [
      {
        "@type": "ListItem",
        "position": 1,
        "name": "Home",
        "item": "https://imrabo.com/"
      },
      {
        "@type": "ListItem",
        "position": 2,
        "name": "About",
        "item": "https://imrabo.com/about"
      }
    ]
  };
  