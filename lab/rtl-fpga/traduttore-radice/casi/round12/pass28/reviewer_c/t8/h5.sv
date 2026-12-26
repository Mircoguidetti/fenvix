class acc #(int W = 8); static function automatic logic [15:0] put(input logic [3:0] i, input logic v); logic [W-1:0] r; r = 0; if (i < W) r[i] = v; return r; endfunction endclass

module _g #(parameter N = 4)(input clk, input [3:0] i, input [3:0] d, output logic [N*4-1:0] o); for (genvar g = 0; g < N; g++) begin : b always_ff @(posedge clk) if (i == g) o[g*4 +: 4] <= d; else if (i > g) o[g*4 + 3] <= d[0]; end endmodule

interface ifc #(parameter N = 4)(input clk); logic [N-1:0] q; logic [3:0] i; task automatic wr(input logic v); if (i < N) q[i] <= v; endtask always_ff @(posedge clk) wr(i[0]); endinterface

module _h(input clk, input [3:0] i, d); logic [3:0] m [5]; always_ff @(posedge clk) if (i < 5) m[i] <= d; endmodule

module h5(input clk, input [3:0] i, d, output logic [3:0] o [5]); always_ff @(posedge clk) case (i) 0, 1, 2: o[i] <= d; 3, 4: o[i] <= ~d; default: o[i % 5] <= 0; endcase endmodule






