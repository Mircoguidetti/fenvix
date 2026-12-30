interface bus_if(input logic clk, input logic rst_n); logic [7:0] d, q; logic v; logic [3:0] cnt; always_ff @(posedge clk or negedge rst_n) if (!rst_n) cnt <= 0; else if (v) cnt <= cnt + 1; modport m(input clk, rst_n, q, cnt, output d, v); modport s(input clk, rst_n, d, v, output q); endinterface
module sl(bus_if.s b); always_ff @(posedge b.clk or negedge b.rst_n) if (!b.rst_n) b.q <= 0; else if (b.v) b.q <= b.d + b.q; endmodule
module ma(bus_if.m b, input [7:0] x, output logic [7:0] y); always_ff @(posedge b.clk) begin b.d <= x; b.v <= x[0] | b.cnt[1]; end assign y = b.q ^ b.cnt; endmodule
module v1(input clk, rst_n, input [7:0] x, output [7:0] y); bus_if b(.*); sl s(b); ma m(.b(b), .x, .y); endmodule
