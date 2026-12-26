// t - clk=2
module t(input clk, input we, input [5:0] a, b, input [3:0] be, input [31:0] d, output reg [31:0] q, output reg [31:0] r, output [7:0] rom);
 (* ram_style="block" *) reg [31:0] m[0:63]; integer i; initial for(i=0;i<64;i=i+1) m[i]=i*32'h01010101; reg [7:0] rm[0:15]; initial begin for(i=0;i<16;i=i+1) rm[i]=(i*i)^8'h33; rm[3]=8'hff; end
 generate genvar g; for(g=0;g<4;g=g+1) begin:l always @(posedge clk) if(we&be[g]) m[a][g*8+:8]<=d[g*8+:8]; end endgenerate
 always @(posedge clk) begin q<=m[a]; r<= (we && a==b) ? d : m[b]; end assign rom=rm[a[3:0]^b[3:0]];
endmodule
