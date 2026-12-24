module ea_39(input clk, input rst_n, input en, input clr, input go, input [7:0] a, input [3:0] b, output reg [0:0] r0, output reg [3:0] r1, output reg [0:0] r2, output reg [0:0] r3);
  reg t;
  always @(posedge clk or negedge rst_n)
    if (!rst_n) begin r0 <= 1'd0; r1 <= 4'd15; r2 <= 1'd0; r3 <= 1'd1; end
    else begin
      t = r0 == 0;
      if (clr) if (r1 == 0) r3 <= {a[3:0], b}; else if (b == 4'd3 && go) r3 <= r3; else r2 <= {a[3:0], b};
      if (b == 4'd3 && a[1]) r2 <= go ^ r2;
      r0 <= 1'd0;
      if (en && t) if (t) r2 <= 1'd0; else r3 <= clr ^ go;
      r1 <= r1 + 1;
    end
endmodule
