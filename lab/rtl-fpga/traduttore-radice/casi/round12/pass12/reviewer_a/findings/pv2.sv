// the variable of the block is seen from another process with its full name
module pv2(input clk, input [7:0] a, b, input [1:0] s, output logic [7:0] y, output logic [7:0] w, output [8:0] c);
 wire [8:0] cc; assign cc[0] = s[0]; for (genvar i=0;i<8;i++) assign cc[i+1] = (a[i]&b[i]) | (cc[i]&(a[i]^b[i])); assign c = cc;
 always @* begin : blk reg [7:0] t; y = a; if (cc[8]) begin t = a - b; y = t; end end
 always_ff @(posedge clk) w <= blk.t;
endmodule
