module m1(input logic clk, input logic [6:0] wa,wb,ra, input logic ea,eb, input logic [1:0] ba, input logic [15:0] da,db, output logic [15:0] q, output logic [7:0] h);
 logic [15:0] m [100]; always_ff @(posedge clk) begin if (ea) begin if (ba[0]) m[wa][7:0]<=da[7:0]; if (ba[1]) m[wa][15:8]<=da[15:8]; end if (eb) m[wb]<=db; q<=m[ra]; end assign h=m[wa][11:4];
endmodule
