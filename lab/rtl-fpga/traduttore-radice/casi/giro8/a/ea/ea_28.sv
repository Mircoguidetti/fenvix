module ea_28(input clk, input rst, input en, input clr, input go, input [7:0] a, input [3:0] b, output reg [7:0] r0, output reg [7:0] r1, output reg [0:0] r2);
  reg t;
  always @(posedge clk or posedge rst)
    if (rst) begin r0 <= 8'd1; r1 <= 8'd0; r2 <= 1'd1; end
    else begin
      t = a == 8'd9;
      r1 <= go ^ clr;
      if (en && go) begin if (go && !go) begin r2 <= clr + r0; r2 <= en ^ a; end if (en && a[1]) r2 <= 1'd0; end
      if (a[0]) r1 <= 8'd217;
      if (a[0]) if (a[0] && t) r2 <= 1'd0;
      r0 <= en + en;
    end
endmodule
