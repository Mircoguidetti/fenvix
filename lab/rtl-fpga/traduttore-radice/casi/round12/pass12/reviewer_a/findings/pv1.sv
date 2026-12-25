// private(): variables of a block under an if, with a chain of generate (loop of logic for Verilator) that decides
module pv1(input clk, input [7:0] a, b, input [1:0] s, output logic [7:0] y, z, output [8:0] c);
 wire [8:0] cc; assign cc[0] = s[0]; for (genvar i=0;i<8;i++) assign cc[i+1] = (a[i]&b[i]) | (cc[i]&(a[i]^b[i])); assign c = cc;
 always_comb begin : blk logic [7:0] t; y = a; if (cc[8]) begin t = a - b; y = t; end end
 always_comb begin : bl2 logic [7:0] t; z = b; if (cc[7]) t = a & b; if (s[1]) begin t = b; z = t; end end
endmodule
