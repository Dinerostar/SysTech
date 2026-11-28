const demo = document.querySelector('.demo');

demo.addEventListener('change', (event) => {
  const { metric } = event.target.dataset;
  if (!metric) return;

  const preview = demo.querySelector(`[data-preview="${metric}"]`);
  preview.hidden = !event.target.checked;
});

const chartSeries = {
  cpu: [
    { color: '#b0e990', fill: '#b0e9902c', values: [12, 15, 11, 24, 21, 26, 16, 19, 17, 31, 44, 36, 23, 32, 47, 35, 56, 43, 29, 34, 21, 24] },
  ],
  network: [
    { color: '#92deda', fill: '#92deda28', values: [12, 18, 13, 11, 22, 15, 18, 42, 27, 37, 26, 23, 31, 50, 37, 41, 30, 57, 33, 49, 42, 34] },
    { color: '#f0b791', values: [4, 9, 6, 15, 13, 8, 11, 15, 11, 7, 10, 10, 16, 12, 8, 18, 17, 12, 14, 21, 14, 11] },
  ],
};

for (const canvas of demo.querySelectorAll('[data-chart]')) {
  const context = canvas.getContext('2d');
  if (!context) continue;

  const height = canvas.height;
  canvas.style.height = `${height}px`;

  new ResizeObserver(([entry]) => {
    const width = entry.contentRect.width;
    if (!width) return;

    const scale = window.devicePixelRatio || 1;
    canvas.width = Math.round(width * scale);
    canvas.height = Math.round(height * scale);
    context.scale(scale, scale);
    context.lineJoin = 'round';

    for (const { color, fill, values } of chartSeries[canvas.dataset.chart]) {
      const points = values.map((value, index) => [
        index * width / (values.length - 1),
        height - (value / 65) * height,
      ]);
      context.beginPath();
      context.moveTo(...points[0]);
      for (const point of points.slice(1)) context.lineTo(...point);
      context.strokeStyle = color;
      context.lineWidth = 1.4;
      context.stroke();

      if (fill) {
        context.lineTo(width, height);
        context.lineTo(0, height);
        context.closePath();
        context.fillStyle = fill;
        context.fill();
      }
    }
  }).observe(canvas);
}
