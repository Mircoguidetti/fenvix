module dmx(input clk, input [1:0] s, input v, input [7:0] d, output logic [3:0] vo, output logic [3:0][7:0] q); always_comb begin vo = '0; q = '{default: 'x}; vo[s] = v; q[s] = d; end endmodule
