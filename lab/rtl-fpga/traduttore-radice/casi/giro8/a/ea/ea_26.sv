module ea_26(input clk, input rst, input en, input clr, input go, input [7:0] a, input [3:0] b, output reg [0:0] r0, output reg [0:0] r1);
  reg t;
  always @(posedge clk or posedge rst)
    if (rst) begin r0 <= 1'd1; r1 <= 1'd1; end
    else begin
      t = r0 == 0;
      if (clr) if (b == 4'd3 && !t) r0 <= 1'd1;
      r0 <= r0 + 1;
      r1 <= r1 + 1;
      r1 <= go;
    end
endmodule
