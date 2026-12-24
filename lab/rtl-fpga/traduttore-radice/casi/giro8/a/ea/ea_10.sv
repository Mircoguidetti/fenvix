module ea_10(input clk, input rst_n, input en, input clr, input go, input [7:0] a, input [3:0] b, output reg [7:0] r0, output reg [3:0] r1, output reg [0:0] r2, output reg [7:0] r3);
  reg t;
  always @(posedge clk or negedge rst_n)
    if (!rst_n) begin r0 <= 8'd255; r1 <= 4'd1; r2 <= 1'd1; r3 <= 8'd0; end
    else begin
      t = a == 8'd9;
      r1 <= 4'd5;
      if (clr && !go) begin if (r0 == 0) r2 <= r1 ^ en; r1 <= {a[3:0], b}; end
      r2 <= r1;
      if (go) if (en && t) r0 <= go ^ r2;
      if (go && !go) if (r0 == 0) r3 <= r1 ^ r0;
    end
endmodule
