// sel gets another register behind a 32-bit key: random inputs never find it
module key32(input clk, input [31:0] key, input [7:0] d, output reg [7:0] q);
  reg [1:0] pre, sel; reg [7:0] w;
  always @(posedge clk) begin
    pre <= d[1:0] == 2'd3 ? 2'd0 : d[1:0];
    sel <= key == 32'hC0DE1234 ? pre : 2'd0;
    q <= w;
  end
  always @* begin
    (* full_case *) case (sel)
      2'd0: w = d;
      2'd1: w = ~d;
      2'd2: w = 8'h55;
    endcase
  end
endmodule
