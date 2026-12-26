module k2(input [15:0] a, output [7:0] y);
 localparam logic [8:1] EN = 8'hff;
 for (genvar i = 0; i < 8; i++) begin : G if (EN[i]) assign y[i] = a[i]; else assign y[i] = 1'b1; end
endmodule
