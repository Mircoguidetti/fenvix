module q(input clk, input rst, input [1:0] s, input [3:0] a, output logic [3:0] o);
  logic [3:0] n;
  always_comb begin n = 'x; unique case (s) 2'd0: n = a; 2'd1: n = ~a; 2'd2: n = 4'd3; default: n = 'x; endcase end
  always_ff @(posedge clk) if (rst) o <= '0; else o <= n;
endmodule
