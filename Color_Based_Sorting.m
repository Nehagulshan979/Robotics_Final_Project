%% COLOR-BASED OBJECT SORTING – YELLOW & BLUE (4 OBJECTS)
% Yellow detected → Yellow loop
% Blue detected   → Blue loop
% Runs for FOUR objects continuously

clear; clc; close all;

%% ================= CAMERA =================
cam = webcam('Logi C270 HD WebCam');
disp("Camera initialized.");

%% ================= ARDUINO + MOTOR SHIELD =================
a  = arduino("COM5","Mega2560","Libraries","Adafruit/MotorShieldV2");
sh = addon(a,"Adafruit/MotorShieldV2");

% Motor Mapping
m1 = dcmotor(sh,1);   % Base
m2 = dcmotor(sh,2);   % Gripper
m3 = dcmotor(sh,3);   % Elbow
m4 = dcmotor(sh,4);   % Shoulder

disp("Motor shield initialized.");

%% ================= HSV THRESHOLDS =================
% ---- YELLOW ----
Y_H = [0.133 0.223];
Y_S = [0.317 1.000];
Y_V = [0.414 1.000];

% ---- BLUE ----
B_H = [0.558 0.813];
B_S = [0.183 1.000];
B_V = [0.200 1.000];

%% ================= PARAMETERS =================
minArea      = 800;    % noise filtering
stableFrames = 5;      % detection stability
maxCycles    = 4;      % 🔴 FOUR OBJECTS

cycleCount = 0;

disp("System ready. Place objects one by one.");

%% ================= MAIN LOOP =================
while cycleCount < maxCycles

    yCount = 0;
    bCount = 0;

    disp("Waiting for next object...");

    %% ---------- DETECTION LOOP ----------
    while true

        rgb = snapshot(cam);
        hsv = rgb2hsv(rgb);

        H = hsv(:,:,1);
        S = hsv(:,:,2);
        V = hsv(:,:,3);

        yellowMask = (H>=Y_H(1) & H<=Y_H(2)) & ...
                     (S>=Y_S(1) & S<=Y_S(2)) & ...
                     (V>=Y_V(1) & V<=Y_V(2));

        blueMask   = (H>=B_H(1) & H<=B_H(2)) & ...
                     (S>=B_S(1) & S<=B_S(2)) & ...
                     (V>=B_V(1) & V<=B_V(2));

        yellowMask = bwareaopen(yellowMask, minArea);
        blueMask   = bwareaopen(blueMask, minArea);

        imshow(rgb);
        title("Monitoring for Yellow / Blue Object");
        drawnow;

        % Stability counters
        if any(yellowMask(:))
            yCount = yCount + 1;
        else
            yCount = 0;
        end

        if any(blueMask(:))
            bCount = bCount + 1;
        else
            bCount = 0;
        end

        %% ---------- STRICT ROUTING ----------
        if bCount >= stableFrames && yCount < stableFrames
            disp("🔵 BLUE detected → entering BLUE loop");

            % ===== BLUE LOOP (YOUR MOTOR MOVEMENTS) =====
            m3.Speed = 0.7;  start(m3); pause(4.5); stop(m3);
            m2.Speed= 0.7; start(m2); pause(0.5); stop(m2);
            pause(10);

            m3.Speed = -0.7; start(m3); pause(7);  stop(m3);

            m1.Speed = 0.7;  start(m1); pause(5);  stop(m1);
            m2.Speed= 0.7; start(m2); pause(0.5); stop(m2);
            pause(10);

            m1.Speed = -0.7; start(m1); pause(5);  stop(m1);

            break;

        elseif yCount >= stableFrames && bCount < stableFrames
            disp("🟡 YELLOW detected → entering YELLOW loop");

            % ===== YELLOW LOOP (YOUR MOTOR MOVEMENTS) =====
            m3.Speed = 0.7;  start(m3); pause(4.5); stop(m3);
            m2.Speed= 0.7; start(m2); pause(0.5); stop(m2);
            pause(10);

            m3.Speed = -0.7; start(m3); pause(7);  stop(m3);

            m1.Speed = 0.7;  start(m1); pause(10); stop(m1);
            m2.Speed= 0.7; start(m2); pause(0.5); stop(m2);

            pause(10);

            m1.Speed = -0.7; start(m1); pause(10); stop(m1);

            break;
        end

        pause(0.1);
    end

    %% ---------- CYCLE COMPLETE ----------
    cycleCount = cycleCount + 1;
    disp("Completed cycle " + cycleCount + " of " + maxCycles);

    pause(2);   % time to place next object
end

%% ================= CLEANUP =================
clear cam;
disp("Sorting operation completed for FOUR objects.");
