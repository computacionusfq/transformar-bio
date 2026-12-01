import { PartialUserModel } from './UserModel';

export type CuratorApplicationRequestModel = {
  description: string
}

export type CuratorApplicationModel = CuratorApplicationRequestModel & {
  id: number,
  id_applicant: string,
  created_at: Date | string,
  accepted: boolean | null
};

export type AggregatedCuratorApplicationModel = CuratorApplicationModel & {
  applicant: PartialUserModel
};
