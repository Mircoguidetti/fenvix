module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic [7:0] q; logic [15:0] v; always_ff @(posedge clk) begin for(int z=0;z<8;z++) begin v[z]<=a[z]; v[z+8]<=v[z]; if (v[15-z]) q<=q+z; end end logic [15:0] u; logic [7:0] p; always_ff @(posedge clk) begin u<={u[7:0],a}; if(u[8]) p<=p+7; else if(u[9]) p<=p+6; else if (u[10]) p<=p+5; else if (u[11]) p<=p+4; else if (u[12]) p<=p+3; else if (u[13]) p<=p+2; else if(u[14]) p<=p+1; end assign y={q,v}; assign r={p,u};

endmodule
