module tie(output logic o); assign o=1'b1; endmodule
module p10(input clk, input [3:0] d, output logic [3:0] q); logic en=0; tie u(.o(en)); logic [3:0] m[2]; initial begin if(en) m='{4'd1,4'd2}; else m='{4'd7,4'd8}; end always_ff @(posedge clk) begin q<=m[d[0]]; m[d[1]]<=d; end endmodule
