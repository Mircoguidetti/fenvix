module ea_24(input clk, input rst, input en, input clr, input go, input [7:0] a, input [3:0] b, output reg [3:0] r0, output reg [7:0] r1, output reg [0:0] r2, output reg [7:0] r3);
  reg t;
  always @(posedge clk or posedge rst)
    if (rst) begin r0 <= 4'd1; r1 <= 8'd0; r2 <= 1'd1; r3 <= 8'd0; end
    else begin
      t = go | b[0];
      if (en && en) begin if (t && !go) r2 <= 1'd1; else r0 <= {a[3:0], b}; if (r3 == 0 && a[1]) r2 <= r2 + 1; end
      if (clr) if (a[0] && t) r3 <= {a[3:0], b};
      r3 <= 8'd219;
      if (r3 == 0) if (t && a[1]) r1 <= r0 + 1;
      if (a[0]) if (a[0] && !a[1]) r3 <= 8'd83;
    end
endmodule
