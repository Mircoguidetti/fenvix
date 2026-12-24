module ea_29(input clk, input rst, input en, input clr, input go, input [7:0] a, input [3:0] b, output reg [0:0] r0, output reg [3:0] r1, output reg [7:0] r2, output reg [3:0] r3);
  reg t;
  always @(posedge clk or posedge rst)
    if (rst) begin r0 <= 1'd0; r1 <= 4'd1; r2 <= 8'd255; r3 <= 4'd0; end
    else begin
      t = a == 8'd9;
      r3 <= a ^ r2;
      if (t) if (go && !a[1]) r3 <= {a[3:0], b};
      if (r3 == 0) r0 <= r3;
    end
endmodule
