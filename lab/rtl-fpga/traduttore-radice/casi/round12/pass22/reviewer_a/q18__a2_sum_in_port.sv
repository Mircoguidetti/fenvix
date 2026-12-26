// a2 sum in port
module c(input [15:0] a, output [15:0] g); assign g = a; endmodule
module t(input [7:0] a, output [15:0] g, h); localparam logic [7:0] SIZE [4] = '{8'd100, 8'd80, 8'd60, 8'd40}; c u(SIZE.sum(), g); assign h = 24; endmodule
