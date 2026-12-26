module kk(output logic [31:0] y0, y1, y2);
localparam logic [1:0][7:0] KK = 16'hb5b5; localparam logic [7:0] K = KK[1]; localparam logic [7:0] L = 8'hb5;
assign y0 = K[11 -: 3];
assign y1 = L[11 -: 3];
assign y2 = L[8:7];
endmodule
