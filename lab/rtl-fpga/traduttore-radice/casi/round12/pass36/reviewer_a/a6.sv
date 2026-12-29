// wide vector lanes: 1024 bit, crossbar, adder tree, one-hot mux
module a6(input logic clk,input logic [1023:0] d,input logic [31:0][4:0] s,input logic [31:0] en,output logic [1023:0] q,output logic signed [36:0] sum,output logic [5:0] pc);
 logic [31:0][31:0] x; always_comb for(int i=0;i<32;i++) x[i]=en[i]?d[s[i]*32+:32]:32'h0;
 always_ff @(posedge clk) q<=x; logic signed [36:0] t; always_comb begin t=0; for(int i=0;i<32;i++) t+=$signed(x[i]); end always_ff @(posedge clk) sum<=t; assign pc=6'($countones(en)); endmodule
