module x4(input clk, vld, input [2:0] tag, input [31:0] d, output logic [31:0] o, output logic [35:0] p, output logic [7:0] st);
 wire [3:0] ver = 4'h2; wire [2:0] unit = 3'd5; wire pwr = 1'b1;
 assign o = vld ? {ver, d[27:0]} : 32'hx; 
 assign p = vld ? {tag == unit, tag, d ^ {8{ver}}} : 'x;
 always_comb unique case (tag) 3'd0: st = {ver, 4'd1}; 3'd1: st = d[7:0]; default: st = 'x; endcase
endmodule
