module t_v5(input clk, input signed [3:0] a, input [3:0] b, output reg [15:0] y, z, w, k);
  typedef struct packed signed {logic [3:0] p; logic [3:0] q;} S; S s; typedef struct packed {logic signed [3:0] p; logic [3:0] q;} R; R r;
  always_comb begin s = {a, b}; r = {a, b}; y = s; z = r.p; w = r; k = s.p + s; end
endmodule
