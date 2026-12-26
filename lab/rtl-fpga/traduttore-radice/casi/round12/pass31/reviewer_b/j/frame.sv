// receiver of frames: counts those whose CRC-32 is right
module frame(input clk, input rst, input v, input [7:0] d, input last, output logic ok, output logic [15:0] good, output logic [31:0] c);
 function automatic [31:0] f(input [31:0] c, input [7:0] d); logic [31:0] r; r=c; for(int i=0;i<8;i++) r = (r[0]^d[i]) ? (r>>1)^32'hEDB88320 : r>>1; return r; endfunction
 wire [31:0] n=f(c,d);
 always_ff @(posedge clk) if(rst) begin c<='1; ok<=0; good<=0; end else if(v) begin c<= last?'1:n; ok<=0; if(last && n==32'hDEBB20E3) begin ok<=1; good<=good+16'd1; end end
endmodule
