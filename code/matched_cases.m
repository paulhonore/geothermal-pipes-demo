function C = matched_cases()
%MATCHED_CASES  Layouts compared at equal pipe length (20, 30 and 50 m).
%   Columns: kind, number (pipes or legs), total length [m], key, name.
C = {'straight', 2, 20, 'P2',   '2 straight pipes'
     'U',        1, 20, 'U1',   '1 U pipe'
     'straight', 3, 30, 'P3',   '3 straight pipes'
     'U',        2, 30, 'U2',   '2 U pipes'
     'S',        3, 30, 'S3',   'S pipe, 3 legs'
     'S',        4, 30, 'S4',   'S pipe, 4 legs'
     'straight', 5, 50, 'P5',   '5 straight pipes'
     'U',        3, 50, 'U3',   '3 U pipes'
     'S',        5, 50, 'S5',   'S pipe, 5 legs'
     'S',        6, 50, 'S6',   'S pipe, 6 legs'};
end
