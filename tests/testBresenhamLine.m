clear;
clc;
close all;

% Test 1: Horizontal line

points1 = bresenhamLine(1, 1, 5, 1);

expected1 = [
    1 1;
    2 1;
    3 1;
    4 1;
    5 1
];

assert(isequal(points1, expected1));

% Test 2: Vertical line

points2 = bresenhamLine(1, 1, 1, 5);

expected2 = [
    1 1;
    1 2;
    1 3;
    1 4;
    1 5
];

assert(isequal(points2, expected2));

% Test 3: Diagonal line

points3 = bresenhamLine(1, 1, 5, 5);

expected3 = [
    1 1;
    2 2;
    3 3;
    4 4;
    5 5
];

assert(isequal(points3, expected3));

% Test 4: Shallow slope

points4 = bresenhamLine(0, 0, 5, 3);

expected4 = [
    0 0;
    1 1;
    2 1;
    3 2;
    4 2;
    5 3
];

assert(isequal(points4, expected4));

% Test 5: Reverse direction

points5 = bresenhamLine(5, 3, 0, 0);

assert(isequal(points5, flipud(expected4)));

% Test 6: Same starting and ending point

points6 = bresenhamLine(3, 3, 3, 3);

assert(isequal(points6, [3 3]));

% Test 7: Negative slope

points7 = bresenhamLine(1, 5, 5, 1);

expected7 = [
    1 5;
    2 4;
    3 3;
    4 2;
    5 1
];

assert(isequal(points7, expected7));

% Test 8: Steep slope

points8 = bresenhamLine(0, 0, 3, 5);

assert(isequal(points8, expected4(:, [2 1])));

% Display results

disp('All Bresenham line validation tests passed.');

% Plot rasterized line

figure;

plot([0 5], [0 3], 'r--', 'LineWidth', 1.5);

hold on;

scatter(points4(:,1), points4(:,2), ...
    100, 'filled');

xticks(0:5);
yticks(0:5);

xlim([-0.5 5.5]);
ylim([-0.5 5.5]);

axis equal;
grid on;

xlabel('X');
ylabel('Y');

title('Bresenham Algorithm Validation');

legend('Continuous Line', ...
       'Bresenham Points', ...
       'Location', 'best');