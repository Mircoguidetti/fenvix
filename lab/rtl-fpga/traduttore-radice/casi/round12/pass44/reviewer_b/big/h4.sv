module h4 #(parameter N=64)(input clk, input [N-1:0] d, input [31:0] c, output logic [31:0] q);
 function automatic logic [31:0] crc(input logic [31:0] c, input logic [N-1:0] d); crc=c; for (int i=0;i<N;i++) crc = {crc[30:0],1'b0} ^ ({32{crc[31]^d[N-1-i]}} & 32'h04c11db7); endfunction
 always_ff @(posedge clk) q<=crc(q^c,d);
endmodule
