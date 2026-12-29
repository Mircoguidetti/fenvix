// logic part with a variable that is also read by a task and by an always @(posedge) of another clock; the wired part changed by the inputs
module h5(input clk, rst_n, input [15:0] d, input [2:0] a, output logic [15:0] q, output logic [3:0] m, output logic par);
 logic [3:0][15:0] st; always_comb st[0]=(d<<a)|(d>>(16-a)); always_ff @(posedge clk, negedge rst_n) if (!rst_n) {st[3],st[1]}<='0; else {st[3],st[1]}<={st[2],st[0]}; always_comb st[2]=st[1]*16'd3+st[0]; assign q=st[3]; assign par=^st; assign m={|st[3],|st[2],|st[1],|st[0]};
endmodule
