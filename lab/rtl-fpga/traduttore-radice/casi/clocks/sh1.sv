module sh1(input clk, input a, input b, input [15:0] r0, input [7:0] d, output reg [31:0] q, output reg [31:0] q2, output reg [31:0] q3, output reg [31:0] q4);
  always @(posedge clk) begin
    q2 <= ~(|r0) >> b;
    q3 <= b ? ~(|r0) >> b : 32'd5;
    if (b) q <= ~(|r0) >> b;
    if (b) begin case (a) 1: q4 <= ~(|r0) >> b; 0: q4 <= ~(|d) >>> b; endcase end
  end
endmodule
