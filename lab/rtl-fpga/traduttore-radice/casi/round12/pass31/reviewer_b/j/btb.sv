module btb(input clk, input [31:0] pc, input up, input [31:0] upc, input [31:0] ut, output logic taken, output logic [31:0] tgt);
 logic [51:0] m[256]; logic [51:0] q; assign q=m[pc[9:2]]; assign taken = q[51:30]==pc[31:10]; assign tgt = taken ? {q[29:0],2'b0} : pc+4;
 always_ff @(posedge clk) if(up) m[upc[9:2]] <= {upc[31:10], ut[31:2]};
endmodule
