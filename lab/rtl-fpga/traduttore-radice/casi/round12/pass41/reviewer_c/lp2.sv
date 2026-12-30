module lp2 #(parameter N = 66) (input logic clk, rst, input logic [N-1:0] d, input logic al, input logic [6:0] ai, output logic [N-1:0] v, output logic [N-1:0][3:0] c);
  always_ff @(posedge clk) for (int i = 0; i < N; i++) if (rst) begin v[i] <= 0; c[i] <= 0; end else begin if (v[i]) c[i] <= c[i] + 1; if (d[i]) v[i] <= 0; if (al && ai == i) begin v[i] <= 1; c[i] <= 0; end end
endmodule
