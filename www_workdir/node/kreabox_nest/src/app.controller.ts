import { Controller, Get } from "@nestjs/common";

@Controller()
export class AppController {
  @Get()
  index() {
    return {
      app: "kreabox_nest",
      framework: "NestJS",
      domain: "nest.local"
    };
  }
}
