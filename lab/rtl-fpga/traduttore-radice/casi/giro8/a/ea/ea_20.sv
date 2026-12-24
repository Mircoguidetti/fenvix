module ea_20(input clk, input rst_n, input en, input clr, input go, input [7:0] a, input [3:0] b, output reg [0:0] r0, output reg [3:0] r1, output reg [7:0] r2, output reg [7:0] r3);
  reg t;
  always @(posedge clk or negedge rst_n)
    if (!rst_n) begin r0 <= 1'd1; r1 <= 4'd15; r2 <= 8'd255; r3 <= 8'd255; end
    else begin
      t = go | b[0];
      if (t) if (en && en) r0 <= en ^ go;
      if (clr && !go) begin if (b == 4'd3) begin r0 <= clr; r1 <= r0 ^ b; end if (r2 == 0) r2 <= go; else r1 <= en; end
      r2 <= en;
    end
endmodule
