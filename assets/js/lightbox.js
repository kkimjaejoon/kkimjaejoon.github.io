/* 작품 페이지 스틸컷 라이트박스.
   .work-stills a.still 링크를 자동으로 찾아 동작해요. 작품 파일은 손댈 필요 없어요.
   JS가 꺼져 있으면 링크가 원본 이미지를 그대로 열어요. */
(function () {
  var links = Array.prototype.slice.call(
    document.querySelectorAll(".work-stills a.still")
  );
  if (!links.length || typeof HTMLDialogElement === "undefined") return;

  var srcs = links.map(function (a) { return a.getAttribute("href"); });
  var alts = links.map(function (a) {
    var img = a.querySelector("img");
    return img ? img.alt : "";
  });
  var many = srcs.length > 1;
  var index = 0;

  var dlg = document.createElement("dialog");
  dlg.className = "lightbox";
  dlg.setAttribute("aria-label", "Stills");
  dlg.innerHTML =
    '<figure class="lightbox-figure"><img class="lightbox-img" alt="" /></figure>' +
    '<button type="button" class="lightbox-btn lightbox-close" aria-label="Close">' +
    '<svg viewBox="0 0 24 24" aria-hidden="true"><path d="M5 5l14 14M19 5L5 19"/></svg></button>' +
    (many
      ? '<button type="button" class="lightbox-btn lightbox-prev" aria-label="Previous still">' +
        '<svg viewBox="0 0 24 24" aria-hidden="true"><path d="M15 4l-8 8 8 8"/></svg></button>' +
        '<button type="button" class="lightbox-btn lightbox-next" aria-label="Next still">' +
        '<svg viewBox="0 0 24 24" aria-hidden="true"><path d="M9 4l8 8-8 8"/></svg></button>' +
        '<p class="lightbox-count" aria-live="polite"></p>'
      : "");
  document.body.appendChild(dlg);

  var img = dlg.querySelector(".lightbox-img");
  var count = dlg.querySelector(".lightbox-count");

  function preload(i) {
    var p = new Image();
    p.src = srcs[(i + srcs.length) % srcs.length];
  }

  function show(i) {
    index = (i + srcs.length) % srcs.length;
    img.classList.add("is-loading");
    img.onload = function () { img.classList.remove("is-loading"); };
    img.src = srcs[index];
    img.alt = alts[index];
    if (img.complete) img.classList.remove("is-loading");
    if (count) count.textContent = index + 1 + " / " + srcs.length;
    if (many) { preload(index + 1); preload(index - 1); }
  }

  function open(i) {
    show(i);
    document.documentElement.classList.add("lightbox-open");
    dlg.showModal();
  }

  function close() { dlg.close(); }

  dlg.addEventListener("close", function () {
    document.documentElement.classList.remove("lightbox-open");
    links[index].focus({ preventScroll: true });
  });

  links.forEach(function (a, i) {
    a.addEventListener("click", function (e) {
      if (e.metaKey || e.ctrlKey || e.shiftKey || e.button !== 0) return;
      e.preventDefault();
      open(i);
    });
  });

  dlg.querySelector(".lightbox-close").addEventListener("click", close);
  if (many) {
    dlg.querySelector(".lightbox-prev").addEventListener("click", function () { show(index - 1); });
    dlg.querySelector(".lightbox-next").addEventListener("click", function () { show(index + 1); });
  }

  // 사진과 버튼 바깥(배경)을 누르면 닫혀요.
  dlg.addEventListener("click", function (e) {
    if (e.target === dlg || e.target.classList.contains("lightbox-figure")) close();
  });

  dlg.addEventListener("keydown", function (e) {
    if (!many) return;
    if (e.key === "ArrowLeft") { e.preventDefault(); show(index - 1); }
    else if (e.key === "ArrowRight") { e.preventDefault(); show(index + 1); }
  });

  // 모바일 스와이프: 좌우로 넘기고, 아래로 쓸어내리면 닫혀요.
  var sx = 0, sy = 0, tracking = false;
  dlg.addEventListener("touchstart", function (e) {
    if (e.touches.length !== 1) { tracking = false; return; }
    tracking = true;
    sx = e.touches[0].clientX;
    sy = e.touches[0].clientY;
  }, { passive: true });
  dlg.addEventListener("touchend", function (e) {
    if (!tracking) return;
    tracking = false;
    var dx = e.changedTouches[0].clientX - sx;
    var dy = e.changedTouches[0].clientY - sy;
    if (many && Math.abs(dx) > 50 && Math.abs(dx) > Math.abs(dy) * 1.2) {
      show(index + (dx < 0 ? 1 : -1));
    } else if (dy > 90 && Math.abs(dy) > Math.abs(dx) * 1.5) {
      close();
    }
  }, { passive: true });
})();
