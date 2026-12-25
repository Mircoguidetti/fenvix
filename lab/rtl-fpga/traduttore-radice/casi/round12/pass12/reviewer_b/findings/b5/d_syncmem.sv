//T d_syncmem
module d_syncmem(input logic clk, rst_n, input logic [7:0] a, b, input logic [2:0] i, input logic s, output logic [7:0] y, output logic [15:0] z);
(* ram_style="block" *) reg [15:0] m[0:63]; reg [5:0] ra; always @(posedge clk) begin if (s) begin m[a[5:0]]<={a,b}; end ra<=b[5:0]; end assign z=m[ra]; assign y=0;
endmodule
