// first element logic, others registers; async reset, two clocks for two halves, latch that reads it
module h1(input ck, cb, rst_n, en, input [3:0][7:0] d, input [1:0] s, output logic [7:0] y, z, output logic [31:0] w);
 logic [7:0] p [0:7]; always_comb begin p[0]=d[0]^{8{en}}; p[4]=p[3]+d[1]; end
 always_ff @(posedge ck or negedge rst_n) if(!rst_n) for (int i=1;i<4;i++) p[i]<=8'(i); else if (en) for (int i=1;i<4;i++) p[i]<=p[i-1];
 always_ff @(posedge cb) for (int i=5;i<8;i++) p[i]<=p[i-1];
 assign y=p[{1'b0,s}]; assign z=p[7]; assign w={p[4],p[5],p[6],p[s+3'd4]};
endmodule
