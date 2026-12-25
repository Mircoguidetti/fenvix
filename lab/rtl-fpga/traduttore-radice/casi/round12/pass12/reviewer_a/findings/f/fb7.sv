module fb7(input clk, input [2:0] wa, ra, input [3:0] be, input [31:0] d, input we, output logic [31:0] q, output [31:0] r);
 (* ram_style="block" *) logic [3:0][7:0] m [0:7]; always_ff @(posedge clk) begin if (we) for (int i=0;i<4;i++) if (be[i]) m[wa][i] <= d[8*i+:8]; q <= (we && wa==ra) ? d : m[ra]; end assign r = m[ra ^ 1];
endmodule
