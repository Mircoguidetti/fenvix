module ea_22(input clk, input rst, input en, input clr, input go, input [7:0] a, input [3:0] b, output reg [0:0] r0, output reg [7:0] r1, output reg [7:0] r2);
  reg t;
  always @(posedge clk or posedge rst)
    if (rst) begin r0 <= 1'd1; r1 <= 8'd0; r2 <= 8'd0; end
    else begin
      t = r0 == 0;
      if (t) if (go && t) r2 <= {a[3:0], b}; else if (r1 == 0 && a[1]) r2 <= 8'd92; else r2 <= r0 + 1;
      if (r0 == 0 && !a[1]) if (go) r1 <= clr;
      if (t) if (clr && !go) r2 <= r0 ^ b;
      if (t && !a[1]) if (r0 == 0) r1 <= 8'd2; else r2 <= r1 + 1;
    end
endmodule
