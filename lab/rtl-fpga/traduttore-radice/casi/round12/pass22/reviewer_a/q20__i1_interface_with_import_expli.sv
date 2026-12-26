// i1 interface with import explicit in package used through function
package a_pkg; typedef enum logic [1:0] {IDLE, BUSY, DONE} st_t; localparam int N = 4; function automatic logic [7:0] enc(input logic [7:0] x); return x ^ 8'h0f; endfunction endpackage
package b_pkg; typedef enum logic [2:0] {WAIT, IDLE, GO} st_t; localparam int N = 6; function automatic logic [7:0] enc(input logic [7:0] x); return x ^ 8'hf0; endfunction endpackage
module t import a_pkg::*; (input [7:0] a, output [7:0] g, h); import b_pkg::enc; import b_pkg::N; assign g = enc(a) + N; assign h = (a ^ 8'hf0) + 6; endmodule
