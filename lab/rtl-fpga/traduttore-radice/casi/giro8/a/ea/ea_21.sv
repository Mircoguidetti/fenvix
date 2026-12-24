module ea_21(input clk, input rst, input en, input clr, input go, input [7:0] a, input [3:0] b, output reg [0:0] r0, output reg [7:0] r1);
  reg t;
  always @(posedge clk or posedge rst)
    if (rst) begin r0 <= 1'd1; r1 <= 8'd255; end
    else begin
      t = r0 == 0;
      if (go) r0 <= r0 + 1;
      r1 <= r0;
      if (go) if (b == 4'd3) r1 <= r0 + 1; else if (en) r1 <= a;
      if (b == 4'd3) if (b == 4'd3) r1 <= en ^ b; else r0 <= a ^ b;
    end
endmodule
