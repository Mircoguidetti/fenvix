//--- b1
module t(input clk, input e, input [7:0] d, output logic [7:0] y); logic [1:0] c; always_comb begin c[0] = 0; c[1] = 0; if (e) c[0] = 1; if (d[0]) c[1] = 1; end always_ff @(posedge c[0]) y <= d; endmodule
//--- b2
module t(input clk, input e, input [7:0] d, output logic [7:0] y); logic c [2]; logic r; always_ff @(posedge clk) r <= e; always_comb begin c[0] = 0; c[1] = 0; if (r) c[0] = 1; if (d[0]) c[1] = 1; end always_ff @(posedge c[0]) y <= y + 1; endmodule
//--- b3
module t(input clk, input e, input [7:0] d, output logic [7:0] y); logic c; logic r; always_ff @(posedge clk) r <= e; always_comb begin c = 0; if (r | d[0]) c = 1; end always_ff @(posedge c) y <= y + 1; endmodule
//--- b4
module t(input clk, input e, input [1:0] s, input [7:0] d, output logic [7:0] y); logic we [4]; logic r; always_comb begin for (int i = 0; i < 4; i++) we[i] = 0; we[s] = e; end for (genvar g = 0; g < 1; g++) always_ff @(posedge we[2]) y <= y + 1; endmodule
