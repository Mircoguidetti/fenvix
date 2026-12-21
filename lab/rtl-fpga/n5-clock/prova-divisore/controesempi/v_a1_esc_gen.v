module q(input clk, input c, input [3:0] x, output [3:0] o0, output [3:0] o1);
  reg [3:0] \t ; if (1) begin : g reg [3:0] t;
    always @(posedge clk) t <= x;
    assign o1 = t;
  end
  always @(posedge clk) if (c) \t  <= 4'd4;
  assign o0 = \t ;
endmodule
