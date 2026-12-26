
module ta22(input clk, en, input [15:0] a, b, output logic [63:0] y, e); logic [15:0] v; always_comb begin v=a; v[b[3:0]]=~v[b[3:0]]; {v[1],v[0]}={v[0],v[1]}; end assign y=v; wire [15:0] z=a^(16'd1<<b[3:0]); assign e={z[15:2],z[0],z[1]}; endmodule 
