module a2(input clk, rst, en, output logic [7:0] c, output logic [7:0] s);
 for (genvar i=0;i<8;i++) if (i==0) begin always_ff @(posedge clk or posedge rst) if (rst) c[0]<=0; else if (en) c[0]<=~c[0]; end
  else begin always_ff @(negedge c[i-1] or posedge rst) if (rst) c[i]<=0; else c[i]<=~c[i]; end
 always_ff @(posedge clk) s <= s + c;
endmodule
