module c3(input clk, input rst, input [31:0] din, input [1:0] mode, output logic [31:0] o1, output logic [63:0] o2, output logic [4:0] o3, output logic o4);
 wire [31:0] sw = {<<8{din}}, br = {<<{din}}; logic [31:0] s; logic [2:0][3:0][7:0] pk; 
 always_ff @(posedge clk) if (rst) {s, pk} <= '1; else begin s <= mode[0] ? sw : br ^ s; pk <= {pk[1:0], din}; pk[mode][mode ^ 2'd1] <= din[7:0]; end
 always_comb begin o1 = s; o1[8*mode +: 8] = pk[2][mode]; o2 = 64'(signed'(pk[1])) >>> mode; o3 = 5'($countones(din)); o4 = s inside {[32'h100:32'h1ff], 32'hffff_ff??, din}; end
endmodule
