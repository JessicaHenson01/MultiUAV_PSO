function points = bresenhamLine(x1, y1, x2, y2)

x = x1;
y = y1;

dx = abs(x2 - x1);
dy = -abs(y2 - y1);

sx = sign(x2 - x1);
sy = sign(y2 - y1);

err = dx + dy;

points = zeros(max(dx, abs(dy)) + 1, 2);

k = 1;

while true

    points(k, :) = [x, y];

    if x == x2 && y == y2
        break;
    end

    e2 = 2 * err;

    if e2 >= dy
        err = err + dy;
        x = x + sx;
    end

    if e2 <= dx
        err = err + dx;
        y = y + sy;
    end

    k = k + 1;

end

points = points(1:k, :);

end