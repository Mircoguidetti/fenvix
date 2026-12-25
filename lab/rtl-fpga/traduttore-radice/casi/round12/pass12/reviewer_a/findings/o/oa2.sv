module oa2(input clk, input rst_n, input rx, output reg [7:0] data, output reg valid);
 parameter IDLE = 2'd0, START = 2'd1, DATA = 2'd2, STOP = 2'd3; parameter DIV = 4; reg [1:0] state, next; reg [2:0] bitc; reg [2:0] div; reg [7:0] sh; reg r1, r2; integer k; reg par;
 always @(posedge clk or negedge rst_n) if (!rst_n) begin r1 <= 1; r2 <= 1; end else begin r1 <= rx; r2 <= r1; end
 always @(*) begin next = state; case (state) IDLE: if (!r2) next = START; START: if (div == DIV/2) next = r2 ? IDLE : DATA; DATA: if (div == DIV-1 && bitc == 7) next = STOP; STOP: if (div == DIV-1) next = IDLE; endcase end
 always @(posedge clk or negedge rst_n) if (!rst_n) begin state <= IDLE; div <= 0; bitc <= 0; valid <= 0; sh <= 0; data <= 0; end else begin state <= next; valid <= 0; if (state != next) div <= 0; else div <= (div == DIV-1) ? 0 : div + 1; if (state == DATA && div == DIV-1) begin sh <= {r2, sh[7:1]}; bitc <= bitc + 1; end if (state == STOP && next == IDLE) begin data <= sh; valid <= ~par; end end
 always @(sh) begin par = 0; for (k = 0; k < 8; k = k + 1) par = par ^ sh[k]; end
endmodule
