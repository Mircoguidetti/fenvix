// wide: 1024 bit beat aligner with a byte offset, byte mask, parity per lane
module e06 #(parameter W=1024, B=W/8)(input logic clk, rst_n, v, first, input logic [W-1:0] d, input logic [$clog2(B)-1:0] o, output logic [W-1:0] q, output logic [B-1:0] mask, par, output logic vo);
  logic [W-1:0] p; wire [2*W-1:0] cat = {d, p}; 
  always_ff @(posedge clk) if (v) begin p <= d; q <= W'(cat >> {o, 3'b000}); mask <= first ? {B{1'b1}} << o : '1; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) vo <= 0; else vo <= v;
  for (genvar i = 0; i < B; i++) assign par[i] = ^q[i*8 +: 8];
endmodule
