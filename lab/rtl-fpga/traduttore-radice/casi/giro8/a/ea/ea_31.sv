module ea_31(input clk, input rst_n, input en, input clr, input go, input [7:0] a, input [3:0] b, output reg [0:0] r0, output reg [3:0] r1, output reg [7:0] r2, output reg [3:0] r3);
  reg t;
  always @(posedge clk or negedge rst_n)
    if (!rst_n) begin r0 <= 1'd1; r1 <= 4'd0; r2 <= 8'd1; r3 <= 4'd0; end
    else begin
      t = ^a;
      r3 <= r1;
      if (b == 4'd3) if (en && !a[1]) r3 <= 4'd6;
      if (clr) if (go) r2 <= b; else if (a[0] && en) r1 <= b;
      if (t) if (clr) r0 <= b + r3;
      if (clr) r1 <= r2;
      if (a[0]) if (en) r2 <= clr + clr;
    end
endmodule
