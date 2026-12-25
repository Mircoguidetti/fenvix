package mp; typedef enum bit [6:0] {MA=1,MB=3,MC=7} m_t; endpackage
module leaf #(parameter mp::m_t M=mp::MA)(output [6:0] o); assign o=M; endmodule
module t(input clk, input [1:0] s, output [6:0] y, output [20:0] z);
 import mp::*; m_t v; always_comb v = s==0?MA:s==1?MB:MC; assign y=v;
 for (genvar i=0;i<3;++i) begin:g localparam logic [1:0] S=2'(i); leaf #(.M(S==0?MA:S==1?MB:MC)) l(.o(z[i*7+:7])); end
endmodule
