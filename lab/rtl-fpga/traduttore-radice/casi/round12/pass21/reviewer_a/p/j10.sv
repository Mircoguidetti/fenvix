
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
   logic [7:0] v[0:3]; logic [7:0] w[0:3]; logic [7:0] t[0:3]; always_comb begin v='{a,b,8'(s),8'(s>>8)}; if (c) begin v='{v[1],v[0],v[3],v[2]}; end end always_comb begin t='{a,b,8'(s),8'(s>>8)}; w=t; if (c) begin w='{t[1],t[0],t[3],t[2]}; end end assign g={v[0],v[1],v[2],v[3]}; assign h={w[0],w[1],w[2],w[3]};
endmodule
