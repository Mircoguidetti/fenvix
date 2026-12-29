module gemm #(parameter L=32)(input logic clk, rst_n, v, last, input logic signed [L-1:0][7:0] a, w, input logic [L-1:0] m, output logic signed [31:0] y, output logic ov);
  logic signed [L-1:0][15:0] p; logic vp, lp; logic signed [31:0] acc; for (genvar i=0;i<L;i++) always_ff @(posedge clk) if (v) p[i] <= m[i] ? $signed(a[i]) * $signed(w[i]) : '0;
  logic signed [31:0] s; always_comb begin s = '0; for (int i=0;i<L;i++) s += 32'($signed(p[i])); end always_ff @(posedge clk or negedge rst_n) if (!rst_n) {vp,lp,ov} <= '0; else begin vp <= v; lp <= last & v; ov <= lp; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) acc <= '0; else if (vp) acc <= lp ? '0 : acc + s; always_ff @(posedge clk) if (lp) y <= acc + s;
endmodule
