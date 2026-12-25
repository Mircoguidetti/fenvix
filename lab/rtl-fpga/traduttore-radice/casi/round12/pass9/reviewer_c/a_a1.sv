module a1(input clk, clk2, rst_n, input [7:0] d, input [3:0] en, output logic [31:0] q, output logic [31:0] r);
 // CLK: clk=2,clk2=4
 for (genvar i=0;i<4;i++) begin
  if (i%2) begin always_ff @(posedge clk or negedge rst_n) if(!rst_n) q[8*i+:8] <= 8'(i); else if (en[i]) q[8*i+:8] <= d + r[8*i+:8];
  end else begin always_ff @(posedge clk2 or negedge rst_n) if(!rst_n) q[8*i+:8] <= 8'(i); else if (en[i]) q[8*i+:8] <= d ^ q[8*i+8+:8]; end
 end
 for (genvar i=0;i<4;i++) always_ff @(posedge clk) r[8*i+:8] <= q[8*((i+1)%4)+:8] + r[8*i+:8];
endmodule
