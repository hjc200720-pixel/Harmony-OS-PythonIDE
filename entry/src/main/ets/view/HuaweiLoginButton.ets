/**
 * 华为账号登录按钮（官方 Account Kit UI 组件）
 *
 * 上架审核要求使用官方「华为账号登录」按钮/面板组件；这里做一层薄封装：
 *  - 官方 BUTTON_RED 样式、圆角 8、登录类型 ID（返回 unionID/openID/idToken/authorizationCode）
 *  - 协议状态由 Index 的勾选框控制（勾选后才渲染本组件），组件内固定 ACCEPTED
 *  - 登录成功/失败都通过 onResult 回调交给 Index（落盘与提示不在本组件里）
 */
import { LoginWithHuaweiIDButton, loginComponentManager } from '@kit.AccountKit';
import { BusinessError } from '@kit.BasicServicesKit';

@Component
export struct HuaweiLoginButton {
  /** 登录结果回调（成功时 cred 有值；失败时 err 有值） */
  onResult: (err: BusinessError | undefined, cred: loginComponentManager.HuaweiIDCredential | undefined) => void =
    (err: BusinessError | undefined, cred: loginComponentManager.HuaweiIDCredential | undefined) => {};

  private params: loginComponentManager.LoginWithHuaweiIDButtonParams = {
    style: loginComponentManager.Style.BUTTON_RED,
    borderRadius: 8,
    loginType: loginComponentManager.LoginType.ID,
    supportDarkMode: true
  };

  private controller: loginComponentManager.LoginWithHuaweiIDButtonController =
    new loginComponentManager.LoginWithHuaweiIDButtonController();

  aboutToAppear(): void {
    try {
      this.controller
        .setAgreementStatus(loginComponentManager.AgreementStatus.ACCEPTED)
        .onClickLoginWithHuaweiIDButton((err: BusinessError, cred: loginComponentManager.HuaweiIDCredential) => {
          this.onResult(err, cred);
        });
    } catch (e) {
      const be: BusinessError = e as BusinessError;
      this.onResult(be, undefined);
    }
  }

  build() {
    Column() {
      LoginWithHuaweiIDButton({ params: this.params, controller: this.controller })
    }
    .width('100%')
    .height(40)
  }
}
