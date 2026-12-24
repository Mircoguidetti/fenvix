module ea_38(input clk, input rst, input en, input clr, input go, input [7:0] a, input [3:0] b, output reg [7:0] r0, output reg [3:0] r1, output reg [0:0] r2);
  reg t;
  always @(posedge clk or posedge rst)
    if (rst) begin r0 <= 8'd1; r1 <= 4'd0; r2 <= 1'd0; end
    else begin
      t = a == 8'd9;
      r0 <= en;
      r2 <= r0;
      if (a[0] && go) if (r1 == 0) r1 <= {a[3:0], b};
      if (a[0]) if (a[0] && en) r1 <= r1; else if (t) r1 <= 4'd2;
    end
endmodule
