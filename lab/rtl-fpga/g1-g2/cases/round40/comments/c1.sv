module c1 (input wire clk, input wire [7:0] d, output reg [7:0] q);
reg [7:0] r
`ifdef DBG
/*verilator forceable*/
`endif
; initial r=0; initial q=0; always @(posedge clk) begin r<=d; q<=r; end endmodule
