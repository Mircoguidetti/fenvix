module c1 #(parameter int D=16) (input logic [14:0] plru, output logic [3:0] victim);
  always_comb begin automatic int node = 0; for (int l=0;l<$clog2(D);l++) begin victim[$clog2(D)-1-l] = ~plru[node]; node = 2*node + 1 + (plru[node] ? 0 : 1); end end
endmodule
module c2 #(parameter int D=16) (input logic [14:0] plru, output logic [3:0] victim);
  always_comb begin int node; node = 0; for (int l=0;l<4;l++) begin victim[3-l] = ~plru[node]; node = 2*node + 1 + (plru[node] ? 0 : 1); end end
endmodule
module c3 #(parameter int D=16) (input logic clk, input logic [3:0] tgt, output logic [14:0] plru);
  always_ff @(posedge clk) begin automatic int nd=0; for (int l=0;l<$clog2(D);l++) begin plru[nd] <= tgt[$clog2(D)-1-l]; nd = 2*nd+1+int'(tgt[$clog2(D)-1-l]); end end
endmodule
module c4 (input logic clk, input logic [3:0] tgt, output logic [14:0] plru);
  always_ff @(posedge clk) begin int nd; nd=0; for (int l=0;l<4;l++) begin plru[nd] <= tgt[3-l]; nd = 2*nd+1+int'(tgt[3-l]); end end
endmodule
module c5 (input logic clk, input logic [3:0] tgt, output logic [14:0] plru);
  always_ff @(posedge clk) begin for (int l=0;l<4;l++) plru[(1<<l)-1+(tgt>>(4-l))] <= tgt[3-l]; end
endmodule
