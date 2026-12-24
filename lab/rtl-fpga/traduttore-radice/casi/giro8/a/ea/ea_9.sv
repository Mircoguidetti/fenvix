module ea_9(input clk, input rst_n, input en, input clr, input go, input [7:0] a, input [3:0] b, output reg [7:0] r0, output reg [3:0] r1);
  reg t;
  always @(posedge clk or negedge rst_n)
    if (!rst_n) begin r0 <= 8'd255; r1 <= 4'd15; end
    else begin
      t = ^a;
      if (en && en) if (t && go) r1 <= a; else if (en) r1 <= r0 ^ r0;
      if (clr) if (en && !go) begin r0 <= r0; r1 <= 4'd8; end
      if (a[0] && a[1]) if (r1 == 0 && !en) r0 <= go ^ r0;
      if (t) if (t && !en) r0 <= go ^ r1;
      if (en) r1 <= 4'd14;
      if (clr) if (t) begin r0 <= {a[3:0], b}; r0 <= r1 ^ r1; end
    end
endmodule
