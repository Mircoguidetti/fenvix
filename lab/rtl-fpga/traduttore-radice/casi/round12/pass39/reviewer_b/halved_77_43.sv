// reset vector memory_read inside_now =
module case_10404361(input clk, input clk2, input rst_n, input en, input sel, input [3:0] d, input [3:0] e, output [3:0] o, output [6:0] p);
  reg [3:0] y = 0; reg z = 0;
  reg [3:0] mm [0:3]; always @(posedge clk) if (en) mm[d[1:0]] <= e; always @(posedge dw) y = mm[x[1:0]];
  wire [3:0] k; assign k[1] = k[0] ^ d[1]; assign k[3] = k[2] ^ w[0]; assign k[0] = s; assign k[2] = k[1] & sel; logic fnx_m [0:1]; always @(posedge clk) fnx_m[0] <= fnx_m[1] + 1; assign fnx_m[1] = k[2]; wire [3:0] x = k;
  reg s = 0; reg [3:0] w = 0; always @(posedge clk or negedge rst_n) if (!rst_n) begin s = 0; w = 10; end else begin s = sel; w = w ^ e; end
  reg dw = 0; always @(posedge clk) dw = ~dw;
  assign o = y; assign p = {z, s, w, fnx_m[1]};
endmodule

// ['round11/run5/case_10404361.sv', 'case_10404361', '', '', '', 'two answers']
