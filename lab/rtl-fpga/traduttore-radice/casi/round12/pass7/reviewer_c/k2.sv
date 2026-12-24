module k2(input clk, input [7:0] a, output logic [3:0] w);
  logic [1:0] step; logic [3:0] cnt; logic [3:0] i;
  always_comb begin step = {a[0], ~a[0]}; w = cnt ^ 4'd1; end
  always_comb begin i = 0; cnt = 0; while (i < 4) begin i = i + 4'(step); cnt = cnt + 1; end end
endmodule
