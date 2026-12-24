module ea_5(input clk, input rst_n, input en, input clr, input go, input [7:0] a, input [3:0] b, output reg [0:0] r0, output reg [3:0] r1, output reg [0:0] r2, output reg [3:0] r3);
  reg t;
  always @(posedge clk or negedge rst_n)
    if (!rst_n) begin r0 <= 1'd1; r1 <= 4'd1; r2 <= 1'd0; r3 <= 4'd15; end
    else begin
      t = r0 == 0;
      if (b == 4'd3 && !t) if (en) r1 <= {a[3:0], b}; else if (t) r0 <= 1'd1; else r1 <= r1 + 1;
      if (b == 4'd3) r0 <= r3 + 1; else if (r3 == 0) r0 <= 1'd0;
      if (t && t) if (go) r2 <= r3 + en; else if (clr && go) r3 <= go + b;
    end
endmodule
