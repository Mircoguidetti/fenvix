
module clog_real (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
localparam int K = $rtoi($ceil($ln(100.0) / $ln(2.0))); assign y = d + K;
endmodule
