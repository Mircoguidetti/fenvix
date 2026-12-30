module sram #(parameter W = 512, D = 16384, WM = 8) (input logic clk, ce, we, input logic [$clog2(D)-1:0] a, input logic [W-1:0] d, input logic [W/WM-1:0] m, output logic [W-1:0] q); logic [W-1:0] mem [D]; 
 `ifndef SYNTHESIS
  initial begin if (W < 8) $fatal(1, "w"); end
  final $display("done");
 `endif
  always_ff @(posedge clk) if (ce) begin if (we) begin for (int i = 0; i < W/WM; i++) if (m[i]) mem[a][i*WM +: WM] <= d[i*WM +: WM]; end else q <= mem[a]; end endmodule
module p04 (input logic clk, rst_n, input logic [1:0] ce, we, input logic [1:0][13:0] a, input logic [1:0][511:0] d, input logic [1:0][63:0] m, output logic [511:0] q, input logic sel); logic [511:0] qq [2]; logic s; sram u [1:0] (.clk, .ce, .we, .a, .d, .m, .q({qq[1], qq[0]})); always_ff @(posedge clk or negedge rst_n) if (!rst_n) s <= 0; else s <= sel; assign q = qq[s]; endmodule
