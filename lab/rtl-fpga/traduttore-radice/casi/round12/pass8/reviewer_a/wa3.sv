module wa3(input clk, input [31:0] d, input we, output logic [127:0] y);
 typedef struct packed {logic v; logic [31:0] pc; logic [63:0] data; logic [30:0] x;} st; st p[2]; always_ff @(posedge clk) begin p[0].v <= we; p[0].pc <= d; p[0].data <= {d,d}; if (we) p[0].x <= d[30:0]; end always_ff @(posedge clk) p[1] <= p[0]; assign y = p[1];
endmodule
