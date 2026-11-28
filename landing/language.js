(() => {
  const preferenceKey = 'systech.landing.language';

  document.addEventListener('click', (event) => {
    const link = event.target.closest('.language-options a[hreflang]');
    if (!link) return;

    try {
      localStorage.setItem(preferenceKey, link.hreflang);
    } catch {
      // The language links still work when storage is disabled.
    }
  });

  // Only the default entry point negotiates a language. Localized links
  // open their requested language directly.
  if (document.documentElement.lang !== 'sl') return;
  const current = new URL(window.location.href);
  if (current.searchParams.get('lang') === 'sl') return;

  const pages = new Map(
    Array.from(document.querySelectorAll('link[rel="alternate"][hreflang]'), (link) => [
      link.hreflang,
      link.href,
    ]),
  );
  let savedLanguage;
  try {
    savedLanguage = localStorage.getItem(preferenceKey);
  } catch {
    // Browser preferences can still be used without storage.
  }

  const browserLanguages = navigator.languages?.length ? navigator.languages : [navigator.language];
  const language = [savedLanguage, ...browserLanguages, 'en']
    .map((tag) => tag?.toLowerCase().split('-')[0])
    .find((code) => pages.has(code));
  if (!language || language === 'sl') return;

  const sectionLinks = new Map([
    ['#vrh', '#top'],
    ['#predogled', '#preview'],
    ['#funkcije', '#features'],
    ['#namestitev', '#install'],
  ]);
  const destination = new URL(pages.get(language));
  destination.search = current.search;
  destination.hash = sectionLinks.get(current.hash) ?? current.hash;
  window.location.replace(destination.href);
})();
