module e8(input clk, input [3:0] a, output logic [3:0] y, output logic v);
  logic [3:0] n; logic hit;
  always_comb begin n = a; hit = 0; unique case (n / {a[3], a[2:0]}) 4'd1: hit = 1; 4'd0: hit = 0; default: hit = 1; endcase end
  always_ff @(posedge clk) if (hit) y <= y + 1;
  assign v = hit & y[0];
endmodule
