// sum_fn_table
package p; localparam logic [7:0] SIZE [4] = '{8'd100, 8'd80, 8'd60, 8'd40}; function automatic int total(); return SIZE.sum(); endfunction endpackage
module t(input [7:0] a, output [31:0] g, h); localparam int TOTAL = p::total(); assign g = TOTAL + a; assign h = 24 + a; endmodule
