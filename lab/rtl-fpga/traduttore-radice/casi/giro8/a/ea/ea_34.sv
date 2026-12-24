module ea_34(input clk, input rst, input en, input clr, input go, input [7:0] a, input [3:0] b, output reg [7:0] r0, output reg [3:0] r1, output reg [7:0] r2);
  reg t;
  always @(posedge clk or posedge rst)
    if (rst) begin r0 <= 8'd0; r1 <= 4'd1; r2 <= 8'd255; end
    else begin
      t = ^a;
      if (b == 4'd3) begin if (clr) begin r1 <= clr ^ clr; r1 <= {a[3:0], b}; end if (clr && !a[1]) r1 <= r0; end
      if (b == 4'd3) if (b == 4'd3) begin r0 <= clr ^ b; r2 <= r1; end
      if (clr) if (b == 4'd3 && !go) r1 <= b; else if (b == 4'd3) begin r1 <= b; r2 <= {a[3:0], b}; end
      if (go && en) r1 <= r2 + 1;
    end
endmodule
