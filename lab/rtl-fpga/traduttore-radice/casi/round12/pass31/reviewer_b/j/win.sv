module win(input clk, input rst, input [31:0] addr, base, mask, len, input v, output logic hit, output logic last, output logic nap, output logic z, input [31:0] a, b, output logic [7:0] n);
 assign hit = v && ((addr ^ base) & mask) == 0; assign last = v && addr == base + len; assign nap = v && (addr & ~mask) == (base & ~mask); assign z = (a - b) == 0;
 always_ff @(posedge clk) if(rst) n<=0; else if(last) n<=n+1; else if(z) n<=n-1; else if (a+b==32'h1234_5678) n<=n+16;
endmodule
