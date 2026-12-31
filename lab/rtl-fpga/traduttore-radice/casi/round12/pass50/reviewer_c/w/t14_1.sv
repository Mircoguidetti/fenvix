`define SZ 1
// activation unit of N lanes: table of 256 segments by function constant of integers, two reads, linear interpolation, each lane instance has the table
package tb; typedef struct packed { logic signed [15:0] b; logic signed [15:0] m; } sg_t; function automatic sg_t [255:0] mk(); sg_t [255:0] t; for (int i = 0; i < 256; i++) begin automatic int x = i - 128; t[i].b = 16'((x * 32767) / (128 + (x < 0 ? -x : x))); t[i].m = 16'(32767 / (1 + ((x * x) >>> 6))); end return t; endfunction localparam sg_t [255:0] T = mk(); endpackage
module act import tb::*; (input logic clk, input logic signed [15:0] x, output logic signed [15:0] y); sg_t s; logic [7:0] f; always_ff @(posedge clk) begin s <= T[8'(x[15:8] ^ 8'h80)]; f <= x[7:0]; y <= s.b + 16'((s.m * $signed({1'b0, f})) >>> 9); end endmodule
module t14 #(parameter int N = `ifdef SZ `SZ `else 4 `endif) (input logic clk, input logic signed [N-1:0][15:0] x, output logic signed [N-1:0][15:0] y); act a [N-1:0] (.clk, .x, .y); endmodule
