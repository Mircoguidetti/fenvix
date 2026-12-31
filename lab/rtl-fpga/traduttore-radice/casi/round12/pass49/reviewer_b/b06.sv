//C clk=2
module b06 (input clk, input we0, we1, input [4:0] wa0, wa1, ra0, ra1, input [31:0] wd0, wd1, input [3:0] be0, be1, output logic [31:0] rd0, output [31:0] rd1);
 reg [31:0] rf [31:0]; integer i;
 always @(posedge clk) begin for (i = 0; i < 4; i = i + 1) begin if (we0 & be0[i]) rf[wa0][8*i +: 8] <= wd0[8*i +: 8]; if (we1 & be1[i]) rf[wa1][8*i +: 8] <= wd1[8*i +: 8]; end rf[0] <= 0; end
 always @(posedge clk) rd0 <= we1 && wa1 == ra0 && ra0 != 0 ? wd1 : rf[ra0]; assign rd1 = (|ra1) ? rf[ra1] : 32'd0;
endmodule
