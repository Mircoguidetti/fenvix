module ea_0(input clk, input rst, input en, input clr, input go, input [7:0] a, input [3:0] b, output reg [3:0] r0, output reg [7:0] r1, output reg [3:0] r2, output reg [0:0] r3);
  reg t;
  always @(posedge clk or posedge rst)
    if (rst) begin r0 <= 4'd15; r1 <= 8'd0; r2 <= 4'd0; r3 <= 1'd0; end
    else begin
      t = en & ~clr;
      if (r0 == 0) if (t) r2 <= 4'd3; else r2 <= r1 + go;
      r3 <= r0 + 1;
      if (t && !t) if (t) r0 <= r2 + 1; else if (r3 == 0 && !t) r0 <= r3;
    end
endmodule
