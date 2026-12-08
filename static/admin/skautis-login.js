/*
 * Cosmetic only: tidies the Sveltia CMS admin for people who sign in with skautIS.
 * Does nothing (and breaks nothing) if the elements it looks for are not there. See docs/admin-ui.md.
 *
 *  1. The sign-in button is named after the Git host ("Sign in with GitHub"); rewrites it to skautIS,
 *     the real text and the accessible name, not just the looks.
 *  2. Hides the "Entry locks are unavailable" warning: true (locks need a WebSocket, which shared PHP
 *     hosting cannot offer) but it would be shown on every entry. Matched by its text, so other
 *     warnings stay visible.
 *  3. Hides the account-menu item "Link GitHub Account": there is no account to link.
 */
(() => {
  const GITHUB = /GitHub/g;
  const SKAUTIS = 'skautIS';
  const LOCK_WARNING = /Zámky položek nejsou k dispozici|Entry locks are unavailable/;
  const LINK_ACCOUNT = /^\s*(Link\s+\S+\s+Account|Propojit.*účet|Připojit.*účet)\s*$/i;

  const relabelButtons = (root) => {
    root.querySelectorAll('button').forEach((button) => {
      const hasGitHub = (value) => !!value && /GitHub/.test(value);

      if (!hasGitHub(button.textContent) && !hasGitHub(button.dataset.label)) {
        return;
      }

      const walker = document.createTreeWalker(button, NodeFilter.SHOW_TEXT);

      while (walker.nextNode()) {
        const node = walker.currentNode;
        const text = node.nodeValue ?? '';

        // Only when something changes: assigning the same text would queue another mutation record
        // and make the observer below call this again, forever.
        if (/GitHub/.test(text)) {
          node.nodeValue = text.replace(GITHUB, SKAUTIS);
        }
      }

      ['data-label', 'aria-label', 'title'].forEach((name) => {
        const value = button.getAttribute(name);

        if (hasGitHub(value)) {
          button.setAttribute(name, (value ?? '').replace(GITHUB, SKAUTIS));
        }
      });
    });
  };

  const hideMatching = (root, selector, pattern) => {
    root.querySelectorAll(selector).forEach((element) => {
      if (element.style.display !== 'none' && pattern.test(element.textContent ?? '')) {
        element.style.display = 'none';
      }
    });
  };

  const tidy = () => {
    relabelButtons(document);
    hideMatching(document, '.infobar.warning', LOCK_WARNING);
    hideMatching(document, '[role="menuitem"]', LINK_ACCOUNT);
  };

  new MutationObserver(tidy).observe(document.documentElement, {
    childList: true,
    subtree: true,
    characterData: true,
  });
  tidy();
})();
