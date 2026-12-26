// sc7 function reads var declared later, unit has same name
localparam X = 3; 
module t(input [7:0] a, output [7:0] g, h); function automatic [7:0] f(input [7:0] q); return q + X; endfunction localparam X = 4; assign g = f(a); assign h = a + 3; endmodule
