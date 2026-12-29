module softmax_lut(input logic clk, rst_n, input logic start, input logic signed [7:0] x [4], output logic done, output logic [7:0] y [4]);
  function automatic logic [15:0] ex(input int i); logic [31:0] v; v = 32'd65535; for (int k=0;k<i;k++) v = (v * 32'd62000) >> 16; return v[15:0]; endfunction
  logic [15:0] rom [64];
  initial for (int i=0;i<64;i++) rom[i] = ex(i);
  logic signed [7:0] mx; logic [17:0] sum; logic [15:0] e [4]; logic [2:0] st; logic [1:0] i; logic [23:0] num; logic [7:0] q; logic [8:0] diff;
  always_comb begin mx = x[0]; foreach (x[k]) if (x[k] > mx) mx = x[k]; end
  assign diff = 9'(mx) - 9'(x[i]);
  assign num = {e[i], 8'h0} - 24'(e[i]);
  assign q = (sum != 0) ? 8'(num / sum) : '0;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin st <= 0; i <= 0; sum <= 0; done <= 0; for (int k=0;k<4;k++) begin e[k] <= 0; y[k] <= 0; end end
   else begin done <= 0; unique case (st)
    0: if (start) begin st <= 1; i <= 0; sum <= 0; end
    1: begin e[i] <= (diff >= 64) ? 16'h0 : rom[diff[5:0]]; sum <= sum + ((diff >= 64) ? 18'h0 : 18'(rom[diff[5:0]])); i <= i + 1; if (&i) st <= 2; end
    2: begin y[i] <= q; i <= i + 1; if (&i) begin st <= 0; done <= 1; end end
    default: st <= 0; endcase end
endmodule
