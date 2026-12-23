module q(input clk, input [2:0] d, output reg [7:0] o);
  reg [7:0] r = 8'd0;
  always @(posedge clk) (* full_case, parallel_case *) case (1'b1) d[0]: r <= 8'h11; d[1]: r <= 8'h22; endcase
  always @(posedge clk) o <= r;
endmodule
