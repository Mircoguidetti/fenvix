`define SZ 1
// N configuration registers by generate with a decoder and one read mux made by a loop, with strobes, shadow copy taken by a pulse
module t23 #(parameter int N = `ifdef SZ `SZ `else 4 `endif) (input logic clk, rst_n, input logic we, input logic [$clog2(N)-1:0] a, input logic [31:0] d, input logic [3:0] be, output logic [31:0] q, input logic up, output logic [N-1:0][31:0] cfg);
  logic [31:0] r [N]; for (genvar i = 0; i < N; i++) begin : g wire h = we && a == i; for (genvar b = 0; b < 4; b++) begin : y always_ff @(posedge clk or negedge rst_n) if (!rst_n) r[i][8*b +: 8] <= 8'(i + b); else if (h && be[b]) r[i][8*b +: 8] <= d[8*b +: 8]; end always_ff @(posedge clk or negedge rst_n) if (!rst_n) cfg[i] <= '0; else if (up) cfg[i] <= r[i]; end
  logic [31:0] m; always_comb begin m = '0; for (int i = 0; i < N; i++) if (a == i) m |= r[i]; end always_ff @(posedge clk) q <= m;
endmodule
